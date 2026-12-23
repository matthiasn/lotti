import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_agent_strategy.dart';
import 'package:lotti/features/goals/workflow/goal_announced_actions.dart';
import 'package:lotti/features/goals/workflow/goal_habit_done_proposal.dart';
import 'package:lotti/features/goals/workflow/goal_habit_tool.dart';
import 'package:lotti/features/goals/workflow/goal_knowledge.dart';
import 'package:lotti/features/goals/workflow/goal_memory_search.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

ToolCall _call({
  required String name,
  required Map<String, dynamic> args,
  String id = 'call-1',
}) => ToolCall(
  id: id,
  type: 'function',
  function: FunctionCall(
    name: name,
    arguments: jsonEncode(args),
  ),
);

void main() {
  late MockAgentSyncService syncService;
  late MockConversationManager manager;
  late GoalAgentStrategy strategy;
  late MockDomainLogger domainLogger;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    syncService = MockAgentSyncService();
    manager = MockConversationManager();
    when(() => manager.messages).thenReturn(const []);
    when(() => syncService.upsertEntity(any())).thenAnswer((_) async {});
    domainLogger = MockDomainLogger();
    strategy = GoalAgentStrategy(
      domainLogger: domainLogger,
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: {'ad-known'},
    );
  });

  String rejection() =>
      (verify(
            () => manager.addToolResponse(
              toolCallId: any(named: 'toolCallId'),
              response: captureAny(named: 'response'),
            ),
          ).captured.last)
          as String;

  test('reply_to_user captures exactly one visible answer', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.replyToUser,
          args: {'message': 'You are one gym visit from being back on pace.'},
        ),
      ],
      manager: manager,
    );
    expect(
      strategy.replyToUser,
      'You are one gym visit from being back on pace.',
    );

    await strategy.processToolCalls(
      toolCalls: [
        _call(
          id: 'call-2',
          name: GoalAgentToolNames.replyToUser,
          args: {'message': 'A second answer.'},
        ),
      ],
      manager: manager,
    );
    expect(strategy.replyToUser, isNot('A second answer.'));
    expect(rejection(), contains('at most once'));
  });

  test(
    'reply_to_user rejects blank copy instead of creating an empty bubble',
    () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.replyToUser,
            args: {'message': '   '},
          ),
        ],
        manager: manager,
      );

      expect(strategy.replyToUser, isNull);
      expect(rejection(), contains('non-empty message'));
    },
  );

  test('update_goal_report accumulates the validated report', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'offTrack',
            'oneLiner': 'Averaging 6.4k of 10k steps.',
            'tldr': 'The rolling week slid under target.',
          },
        ),
      ],
      manager: manager,
    );
    expect(strategy.hasReport, isTrue);
    expect(strategy.reportStatus, GoalTrackStatus.offTrack);
    expect(strategy.reportOneLiner, 'Averaging 6.4k of 10k steps.');
    expect(strategy.reportContent, isNull);
  });

  group('report sections written beside the report', () {
    // The exact split a glm-5.3-flash compaction run produced: `tldr` and
    // `rollingWindow` inside `report`, the other four beside it — every
    // section present and correct, and all of it refused. 9 of 30 wakes.
    Map<String, dynamic> split({Map<String, dynamic> extraReport = const {}}) =>
        {
          'status': 'achieved',
          'oneLiner': 'Goal achieved: 10,400 against the 10,000 target.',
          'currentPeriod': 'The rolling week is complete at 10,400 steps.',
          'latestChange': '',
          'coverage': 'Full coverage: 7 of 7 days logged.',
          'nextActions': {
            'now': <Object?>[],
            'later': ['Keep the lunch loop.'],
          },
          'report': {
            'tldr': 'The goal is achieved and holding.',
            'rollingWindow': 'Rolling 7-day average stands at 10,400.',
            ...extraReport,
          },
        };

    test('are read from beside it and the report is accepted', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(name: GoalAgentToolNames.updateGoalReport, args: split()),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isTrue);
      expect(strategy.reportStatus, GoalTrackStatus.achieved);
    });

    test(
      'a section already inside the report wins over one beside it',
      () async {
        await strategy.processToolCalls(
          toolCalls: [
            _call(
              name: GoalAgentToolNames.updateGoalReport,
              args: split(
                extraReport: {'coverage': 'Inside: 6 of 7 days logged.'},
              ),
            ),
          ],
          manager: manager,
        );

        expect(strategy.hasReport, isTrue);
        expect(strategy.reportContent, contains('Inside: 6 of 7 days logged.'));
        expect(strategy.reportContent, isNot(contains('Full coverage')));
      },
    );

    test('a now list written beside nextActions is read into it', () async {
      // glm-5.3: `nextActions: {later: [...]}` with `now: []` as its sibling.
      final args = split();
      final report = Map<String, dynamic>.from(args['report'] as Map)
        ..addAll({
          'currentPeriod': args.remove('currentPeriod'),
          'latestChange': args.remove('latestChange'),
          'coverage': args.remove('coverage'),
          'nextActions': {
            'later': ['Keep the lunch loop.'],
          },
          'now': <Object?>[],
        });
      args
        ..remove('nextActions')
        ..['report'] = report;

      await strategy.processToolCalls(
        toolCalls: [
          _call(name: GoalAgentToolNames.updateGoalReport, args: args),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isTrue);
    });

    test('an action list the model omitted counts as empty', () async {
      // Reversed on evidence. This was refused at first, on the reasoning that
      // the slot must be present; the next full run lost 4 of 30 compaction
      // wakes on glm-5.3-flash to reports carrying only `later`. `now` is a
      // filter — nothing requires an item — so absent and empty persist the
      // same report.
      final args = split();
      final report = Map<String, dynamic>.from(args['report'] as Map)
        ..addAll({
          'currentPeriod': args.remove('currentPeriod'),
          'latestChange': args.remove('latestChange'),
          'coverage': args.remove('coverage'),
          'nextActions': {
            'later': ['Keep the lunch loop.'],
          },
        });
      args
        ..remove('nextActions')
        ..['report'] = report;

      await strategy.processToolCalls(
        toolCalls: [
          _call(name: GoalAgentToolNames.updateGoalReport, args: args),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isTrue);
      expect(strategy.reportContent, contains('Keep the lunch loop.'));
    });

    test('a prose section omitted from both places is still refused', () async {
      // Only the action lists default. A missing narrative section is a
      // report with a hole in it, not an empty list.
      final args = split();
      final report = Map<String, dynamic>.from(args['report'] as Map)
        ..addAll({
          'latestChange': args.remove('latestChange'),
          'coverage': args.remove('coverage'),
          'nextActions': args.remove('nextActions'),
        });
      args
        ..remove('currentPeriod')
        ..['report'] = report;

      await strategy.processToolCalls(
        toolCalls: [
          _call(name: GoalAgentToolNames.updateGoalReport, args: args),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isFalse);
    });

    test('a oneLiner written inside the report is read from there', () async {
      // glm-5.3-flash: status correct, every section present, and oneLiner
      // one level too deep.
      final args = split();
      final oneLiner = args.remove('oneLiner');
      final report = Map<String, dynamic>.from(args['report'] as Map)
        ..addAll({
          'oneLiner': oneLiner,
          'currentPeriod': args.remove('currentPeriod'),
          'latestChange': args.remove('latestChange'),
          'coverage': args.remove('coverage'),
          'nextActions': args.remove('nextActions'),
        });
      args['report'] = report;

      await strategy.processToolCalls(
        toolCalls: [
          _call(name: GoalAgentToolNames.updateGoalReport, args: args),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isTrue);
      expect(strategy.reportOneLiner, oneLiner);
    });

    test('a section missing from both places is still refused', () async {
      final args = split()..remove('coverage');
      await strategy.processToolCalls(
        toolCalls: [
          _call(name: GoalAgentToolNames.updateGoalReport, args: args),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isFalse);
    });
  });

  test(
    'structured report sections become the persisted visible summary',
    () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.updateGoalReport,
            args: {
              'status': 'insufficientData',
              'oneLiner': 'Today is handled; the rolling window still lags.',
              'report': {
                'tldr': 'Where the goal stands right now.',
                'currentPeriod':
                    'Blood pressure logging is complete today at 125/84.',
                'rollingWindow':
                    'Rolling averages remain above target at 127/89.',
                'latestChange':
                    'Blood pressure improved from 129/94 to 125/84.',
                'coverage': 'Two readings make the series sparse.',
                'nextActions': {
                  'now': <Object>[],
                  'later': ['Keep taking the medication tomorrow.'],
                },
              },
              'content': 'Take medication today.',
            },
          ),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isTrue);
      // The two tiers are distinct, which is the whole point: the card shows
      // the TLDR collapsed and opens the composed body behind "Show more".
      // Composing the sections into the TLDR left the content null, and the
      // card's `content != tldr` test then found nothing to expand — the
      // report rendered as one unbroken wall with no way to shorten it.
      expect(strategy.reportTldr, 'Where the goal stands right now.');
      expect(
        strategy.reportContent,
        'Blood pressure logging is complete today at 125/84.\n\n'
        'Rolling averages remain above target at 127/89.\n\n'
        'Blood pressure improved from 129/94 to 125/84.\n\n'
        'Two readings make the series sparse.\n\n'
        'Keep taking the medication tomorrow.',
      );
      // The free-form `content` argument is still ignored alongside a
      // structured report, so it cannot reintroduce a filtered action.
      expect(strategy.reportContent, isNot(contains('Take medication today.')));
    },
  );

  test(
    'only deterministically allowed current actions become visible',
    () async {
      final gated = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: 'goal-1',
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {},
        allowedCurrentActionCriterionIds: const {'health-weight'},
      );
      await gated.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.updateGoalReport,
            args: {
              'status': 'insufficientData',
              'oneLiner': 'One measurement remains.',
              'report': {
                'tldr': 'Where the goal stands right now.',
                'currentPeriod': 'Weight is not measured today.',
                'rollingWindow': 'The rolling weight average is above target.',
                'latestChange': '',
                'coverage': 'Today is missing from the series.',
                'nextActions': {
                  'now': [
                    {
                      'criterionId': 'health-weight',
                      'action': 'Log weight today.',
                    },
                    {
                      'criterionId': 'habit-bp-meds',
                      'action': 'Take medication today.',
                    },
                  ],
                  'later': <Object>[],
                },
              },
            },
          ),
        ],
        manager: manager,
      );

      expect(gated.reportContent, contains('Log weight today.'));
      expect(gated.reportContent, isNot(contains('Take medication today.')));
    },
  );

  test('a status token in visible prose is rejected, not published', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'insufficientData',
            'oneLiner': 'Not enough readings yet.',
            'report': {
              'tldr': 'The overall status is insufficientData right now.',
              'currentPeriod': 'Nothing logged today.',
              'rollingWindow': 'The rolling window is thin.',
              'latestChange': '',
              'coverage': 'Two of seven days carry data.',
              'nextActions': {'now': <Object>[], 'later': <Object>[]},
            },
          },
        ),
      ],
      manager: manager,
    );

    // The prompt says status names are field values, never prose. That
    // instruction was the only thing standing between a weaker model and
    // "the overall status is insufficientData" reaching the user.
    expect(strategy.hasReport, isFalse);
    final error = rejection();
    expect(error, contains('insufficientData'));
    expect(error, contains('not prose'));
  });

  test('the rejection quotes the sentence the token sits in', () async {
    // A deepseek-v4.1-flash compaction wake was told only that "atRisk" was
    // not prose and resubmitted the identical seven-slot report, so its one
    // forced retry fixed nothing. Naming the sentence is what makes the retry
    // able to find it.
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'atRisk',
            'oneLiner': 'Averaging 8,500 against the 10,000 target.',
            'report': {
              'tldr':
                  'Steps are climbing. The goal stands at atRisk: the '
                  'rolling average is 8,500. It is up from last week.',
              'currentPeriod': 'Nothing is outstanding today.',
              'rollingWindow': 'Rolling 7 days: 8,500 against 10,000.',
              'latestChange': '',
              'coverage': 'Seven of seven days logged.',
              'nextActions': {'now': <Object>[], 'later': <Object>[]},
            },
          },
        ),
      ],
      manager: manager,
    );

    final error = rejection();
    expect(
      error,
      contains(
        'appears in: "The goal stands at atRisk: the rolling average is '
        '8,500."',
      ),
    );
    expect(error, isNot(contains('Steps are climbing')));
    expect(error, isNot(contains('up from last week')));
  });

  test('status names that are ordinary English stay legal in prose', () async {
    // `recovering` and `achieved` are words, not identifiers: a recovering
    // goal's report is supposed to say so. Refusing them lost every such
    // report in the goal-outcomes eval, including on the forced retry.
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'recovering',
            'oneLiner': "You're recovering nicely this week.",
            'report': {
              'tldr': 'Recovering: the last three days are at pace.',
              'currentPeriod': 'On pace yesterday.',
              'rollingWindow':
                  'Still under target, but you achieved it '
                  'three days running.',
              'latestChange': 'Up from last week.',
              'coverage': 'Seven of seven days carry data.',
              'nextActions': {'now': <Object>[], 'later': <Object>[]},
            },
          },
        ),
      ],
      manager: manager,
    );

    expect(strategy.hasReport, isTrue);
    expect(strategy.reportStatus, GoalTrackStatus.recovering);
  });

  test('every camelCase status name is still rejected in prose', () async {
    // Pins the whole banned set, so narrowing the rule to identifiers cannot
    // silently drop one of them.
    for (final token in ['onTrack', 'atRisk', 'offTrack', 'insufficientData']) {
      final fresh = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: 'goal-1',
        threadId: 'thread-1',
        runKey: 'run-$token',
        knownAdIds: const {},
      );
      await fresh.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.updateGoalReport,
            args: {
              'status': token,
              'oneLiner': 'This goal is $token right now.',
              'tldr': 'Steady week.',
            },
          ),
        ],
        manager: manager,
      );

      expect(fresh.hasReport, isFalse, reason: token);
      expect(
        rejection(),
        contains('"$token" is a status field value, not prose'),
        reason: token,
      );
    }
  });

  test('a status name is still required in the status FIELD', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'insufficientData',
            'oneLiner': 'Not enough readings yet.',
            'report': {
              'tldr': 'Two days of data so far.',
              'currentPeriod': 'Nothing logged today.',
              'rollingWindow': 'The rolling window is thin.',
              'latestChange': '',
              'coverage': 'Two of seven days carry data.',
              'nextActions': {'now': <Object>[], 'later': <Object>[]},
            },
          },
        ),
      ],
      manager: manager,
    );

    // The guard must read prose only — rejecting the field itself would make
    // the tool impossible to call.
    expect(strategy.hasReport, isTrue);
    expect(strategy.reportStatus, GoalTrackStatus.insufficientData);
  });

  test('structured report rejects empty current or rolling standing', () async {
    for (final emptyKey in ['currentPeriod', 'rollingWindow']) {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.updateGoalReport,
            args: {
              'status': 'offTrack',
              'oneLiner': 'Behind.',
              'report': {
                'tldr': 'Where the goal stands right now.',
                'currentPeriod': emptyKey == 'currentPeriod'
                    ? ''
                    : 'Nothing completed.',
                'rollingWindow': emptyKey == 'rollingWindow'
                    ? ''
                    : 'The rolling window is behind.',
                'latestChange': '',
                'coverage': '',
                'nextActions': {
                  'now': <Object>[],
                  'later': ['Keep going.'],
                },
              },
            },
          ),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isFalse, reason: emptyKey);
      expect(rejection(), contains('structured report'));
    }
  });

  test(
    'structured report rejects malformed next actions without a fallback',
    () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.updateGoalReport,
            args: {
              'status': 'offTrack',
              'oneLiner': 'Behind.',
              'report': {
                'tldr': 'Where the goal stands right now.',
                'currentPeriod': 'Nothing completed.',
                'rollingWindow': 'The rolling window is behind.',
                'latestChange': '',
                'coverage': '',
                'nextActions': 'Walk tomorrow',
              },
            },
          ),
        ],
        manager: manager,
      );

      expect(strategy.hasReport, isFalse);
      expect(rejection(), contains('structured report'));
    },
  );

  test('a report status contradicting the deterministic FACTS is '
      'rejected — the computed status is authoritative', () async {
    final gated = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      expectedStatus: GoalTrackStatus.offTrack,
    );
    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {'status': 'onTrack', 'oneLiner': 'All good!', 'tldr': 'x'},
        ),
      ],
      manager: manager,
    );
    expect(gated.hasReport, isFalse);
    expect(rejection(), contains('"offTrack"'));

    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {'status': 'offTrack', 'oneLiner': 'Behind.', 'tldr': 'x'},
        ),
      ],
      manager: manager,
    );
    expect(gated.reportStatus, GoalTrackStatus.offTrack);
  });

  test('a report breaking several rules is told about all of them', () async {
    // Sequential rejection cost one round trip per rule: the model fixed
    // what it was told and tripped the next rule on the way out. A wake gets
    // exactly ONE forced report retry, so two rules reported one at a time
    // ended the wake with no standing report at all — which the outcome eval
    // caught happening on 8 of one model's 9 failures.
    final gated = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      expectedStatus: GoalTrackStatus.offTrack,
      expectedRollingAggregates: const ['6000'],
    );
    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            // Three rules at once: a status contradicting FACTS, a status
            // token used as prose, and a rolling standing that never quotes
            // the deterministic aggregate.
            'status': 'atRisk',
            'oneLiner': 'The goal is atRisk this week.',
            'report': {
              'tldr': 'Slightly behind.',
              'currentPeriod': 'Around 6.4k yesterday.',
              'rollingWindow': 'Averaging about 6.5k steps a day.',
              'latestChange': 'Down from last week.',
              'coverage': '7 days.',
              'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
            },
          },
        ),
      ],
      manager: manager,
    );

    expect(gated.hasReport, isFalse);
    final refusal = rejection();
    expect(refusal, contains('broke 3 rules'));
    expect(refusal, contains('fix all of them in one call'));
    // Each rule named, so one retry can satisfy every one of them.
    expect(refusal, contains('is a status field value, not prose'));
    expect(refusal, contains('the FACTS trackStatus is "offTrack"'));
    expect(refusal, contains('6000 is missing'));
    // Numbered, because an unstructured concatenation of three sentences is
    // what the model has to act on.
    expect(refusal, contains('1)'));
    expect(refusal, contains('3)'));

    // And the corrected report — every rule honoured at once — lands.
    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'offTrack',
            'oneLiner': 'Well under the daily target.',
            'report': {
              'tldr': 'Behind on steps.',
              'currentPeriod': 'Around 6.4k yesterday.',
              'rollingWindow': 'Averaging 6000 steps a day against 10000.',
              'latestChange': 'Down from last week.',
              'coverage': '7 days.',
              'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
            },
          },
        ),
      ],
      manager: manager,
    );
    expect(gated.reportStatus, GoalTrackStatus.offTrack);
  });

  test(
    'a report the parser refused is still checked against the rules',
    () async {
      // `latestChange` is simply absent — a slot a model with nothing to report
      // omits, and one `tryParse` requires to be PRESENT even when empty. The
      // parse therefore fails, and every field it would have exposed used to
      // become unreadable: the status-token scan lost the structured slots and
      // the aggregate rule stopped applying altogether. The model was told only
      // that its report was incomplete, fixed the shape, and met those rules for
      // the first time on the one forced retry a wake gets — the sequential
      // rejection batching exists to prevent, reached through the parse path.
      final gated = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: 'goal-1',
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {},
        expectedStatus: GoalTrackStatus.offTrack,
        expectedRollingAggregates: const ['6000'],
      );
      await gated.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.updateGoalReport,
            args: {
              // Status agrees with FACTS and `oneLiner` is clean, so the two
              // violations below can only be found inside the structured slots
              // the failed parse used to hide.
              'status': 'offTrack',
              'oneLiner': 'Well under the daily target.',
              'report': {
                'tldr': 'Behind on steps.',
                'currentPeriod': 'The current period reads offTrack.',
                'rollingWindow': 'Averaging about 6.5k steps a day.',
                'coverage': '7 days.',
                'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
              },
            },
          ),
        ],
        manager: manager,
      );

      expect(gated.hasReport, isFalse);
      final refusal = rejection();
      expect(refusal, contains('broke 3 rules'));
      expect(refusal, contains('a complete structured report'));
      // Both of these were unreachable while the parse failure hid the slots.
      expect(
        refusal,
        contains('"offTrack" is a status field value, not prose'),
      );
      expect(refusal, contains('6000 is missing'));

      // One retry, every rule honoured, and the report lands.
      await gated.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.updateGoalReport,
            args: {
              'status': 'offTrack',
              'oneLiner': 'Well under the daily target.',
              'report': {
                'tldr': 'Behind on steps.',
                'currentPeriod': 'Around 6.4k yesterday.',
                'rollingWindow': 'Averaging 6000 steps a day against 10000.',
                'latestChange': 'Down from last week.',
                'coverage': '7 days.',
                'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
              },
            },
          ),
        ],
        manager: manager,
      );
      expect(gated.reportStatus, GoalTrackStatus.offTrack);
    },
  );

  test('an absent rolling standing is reported once, not twice', () async {
    // The lenient view reads a missing slot as empty, and an empty standing
    // trivially fails "quote 6000". Reporting that alongside "incomplete"
    // would tell the model twice that a section it never wrote is wrong.
    final gated = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      expectedStatus: GoalTrackStatus.offTrack,
      expectedRollingAggregates: const ['6000'],
    );
    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'offTrack',
            'oneLiner': 'Well under the daily target.',
            'report': {
              'tldr': 'Behind on steps.',
              'currentPeriod': 'Around 6.4k yesterday.',
              'latestChange': 'Down from last week.',
              'coverage': '7 days.',
              'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
            },
          },
        ),
      ],
      manager: manager,
    );

    expect(gated.hasReport, isFalse);
    final refusal = rejection();
    expect(refusal, contains('a complete structured report'));
    expect(refusal, isNot(contains('6000 is missing')));
    // A single problem keeps the plain wording — no "broke N rules" envelope.
    expect(refusal, isNot(contains('broke')));
  });

  test('a single broken rule reads exactly as it always did', () async {
    // The envelope is for the multiple case only: one problem must not gain
    // a "broke 1 rules" preamble.
    final gated = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      expectedStatus: GoalTrackStatus.offTrack,
    );
    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'atRisk',
            'oneLiner': 'Slightly behind.',
            'tldr': 'A little under target.',
          },
        ),
      ],
      manager: manager,
    );
    expect(
      rejection(),
      'Error: the FACTS trackStatus is "offTrack" and it is authoritative '
      '— use it verbatim.',
    );
  });

  test('a missing status does not also report a status mismatch', () async {
    // "needs status" and "the status is wrong" are the same defect stated
    // twice; reporting both would make the model hunt for a second problem
    // that does not exist.
    final gated = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      expectedStatus: GoalTrackStatus.offTrack,
    );
    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {'oneLiner': 'Behind.', 'tldr': 'Behind on steps.'},
        ),
      ],
      manager: manager,
    );
    final refusal = rejection();
    expect(refusal, contains('needs status'));
    expect(refusal, isNot(contains('broke')));
    expect(refusal, isNot(contains('authoritative')));
  });

  test('a rolling standing quoting the latest reading instead of the '
      'aggregate is rejected', () async {
    // Every evaluated model substitutes the latest weigh-in for the 7-day
    // mean on the multi-series health goal — 94 kg where FACTS say 95 — which
    // publishes a wrong number, not a wording variant. Same authority as the
    // track status: the deterministic aggregate wins.
    Map<String, Object?> report(String rollingWindow) => {
      'status': 'offTrack',
      'oneLiner': 'Behind.',
      'report': {
        'tldr': 'Behind on weight.',
        'currentPeriod': 'Latest weigh-in 94 kg.',
        'rollingWindow': rollingWindow,
        'latestChange': '95 to 94 kg.',
        'coverage': '3 weigh-ins.',
        'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
      },
    };
    final gated = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      expectedRollingAggregates: const ['95'],
    );
    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: report('Weight averages 94 kg against a 88 kg target.'),
        ),
      ],
      manager: manager,
    );
    expect(gated.hasReport, isFalse);
    final refusal = rejection();
    expect(refusal, contains('95'));
    expect(refusal, contains('never the latest reading'));

    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: report('Weight averages 95 kg against a 88 kg target.'),
        ),
      ],
      manager: manager,
    );
    expect(gated.reportStatus, GoalTrackStatus.offTrack);
  });

  test(
    'a recomputed precision does not count as quoting the aggregate',
    () async {
      // The motivating fabrication: FACTS carry 127, the model wrote "127.85".
      // Substring matching accepted it, so the check passed exactly the output
      // it exists to reject.
      Future<GoalAgentStrategy> attempt(String rollingWindow) async {
        final gated = GoalAgentStrategy(
          domainLogger: MockDomainLogger(),
          syncService: syncService,
          agentId: 'goal-1',
          threadId: 'thread-1',
          runKey: 'run-1',
          knownAdIds: const {},
          expectedRollingAggregates: const ['127'],
        );
        await gated.processToolCalls(
          toolCalls: [
            _call(
              name: GoalAgentToolNames.updateGoalReport,
              args: {
                'status': 'offTrack',
                'oneLiner': 'Behind.',
                'report': {
                  'tldr': 'Behind on blood pressure.',
                  'currentPeriod': 'Latest systolic 125.',
                  'rollingWindow': rollingWindow,
                  'latestChange': '129 to 125.',
                  'coverage': '2 readings.',
                  'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
                },
              },
            ),
          ],
          manager: manager,
        );
        return gated;
      }

      expect(
        (await attempt('Systolic averages 127.85 mmHg.')).hasReport,
        isFalse,
      );
      expect(
        (await attempt('Systolic averages 1127 mmHg.')).hasReport,
        isFalse,
      );
      // The genuine quote is accepted, punctuation and units included.
      expect((await attempt('Systolic averages 127 mmHg.')).hasReport, isTrue);
      expect(
        (await attempt('Systolic sits at 127, above target.')).hasReport,
        isTrue,
      );
    },
  );

  test('a reader-formatted aggregate still counts as quoting it', () async {
    // FACTS carry a bare Dart number; a report writes the number the way a
    // reader expects to see it. Digit-exact matching rejected EVERY
    // four-digit aggregate from every evaluated model — "8,600" against
    // 8600 — while passing every three-digit one, so the health goals
    // passed and the step goals lost their reports entirely.
    Future<bool> accepts(String rollingWindow, String aggregate) async {
      final gated = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: 'goal-1',
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {},
        expectedRollingAggregates: [aggregate],
      );
      await gated.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.updateGoalReport,
            args: {
              'status': 'offTrack',
              'oneLiner': 'Behind.',
              'report': {
                'tldr': 'Behind on steps.',
                'currentPeriod': 'Yesterday was light.',
                'rollingWindow': rollingWindow,
                'latestChange': 'Down on the week.',
                'coverage': '7 days.',
                'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
              },
            },
          ),
        ],
        manager: manager,
      );
      return gated.hasReport;
    }

    // What the models actually write, captured from live runs.
    for (final written in [
      'Rolling 7-day average is 8,600 steps against a 10,000 target.',
      'Rolling 7-day mean is ~8,600 steps (attainment 0.86).',
      // Locales that group with a period or a space.
      'Der 7-Tage-Schnitt liegt bei 8.600 Schritten.',
      'La moyenne sur 7 jours est de 8 600 pas.',
      // The number ending the sentence: the trailing period is punctuation,
      // not a decimal point, and rejecting it was a plain bug.
      'The rolling seven-day average is 8600.',
    ]) {
      expect(
        await accepts(written, '8600'),
        isTrue,
        reason: 'must accept: $written',
      );
    }

    // And the fabrications this check exists for are still refused — the
    // normalization must not buy acceptance with accuracy.
    for (final fabricated in [
      // A recomputed precision FACTS never carried.
      'Rolling average 8600.42 steps.',
      // A different number that merely contains the digits.
      'Rolling average 18600 steps.',
      // Grouped, but a different value.
      'Rolling 7-day average is 8,700 steps.',
    ]) {
      expect(
        await accepts(fabricated, '8600'),
        isFalse,
        reason: 'must refuse: $fabricated',
      );
    }
  });

  test('normalizing separators never destroys a raw match', () async {
    // "weight 95 100" reads as two numbers; collapsing the space would hide
    // the 95. The raw text is tried first for exactly this reason.
    final gated = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      expectedRollingAggregates: const ['95'],
    );
    await gated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'offTrack',
            'oneLiner': 'Behind.',
            'report': {
              'tldr': 'Behind on weight.',
              'currentPeriod': 'Weighed in today.',
              'rollingWindow': 'Rolling weight 95 100 g above target.',
              'latestChange': 'Down 1 kg.',
              'coverage': '3 weigh-ins.',
              'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
            },
          },
        ),
      ],
      manager: manager,
    );
    expect(gated.hasReport, isTrue);
  });

  test('the reply carries a banner request in any language', () async {
    // The regex detector reads English only, and a wake whose ad tools were
    // withheld cannot carry the intent through a typed create_goal_ad call.
    // Without this the German request below would silently get no banner.
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.replyToUser,
          args: {
            'message': 'Alles klar — ein neues Banner kommt.',
            'userAskedForBanner': true,
          },
        ),
      ],
      manager: manager,
    );
    expect(strategy.bannerRequested, isTrue);
    expect(strategy.replyToUser, 'Alles klar — ein neues Banner kommt.');
  });

  test('an ordinary reply declares no banner request', () async {
    // Absent and false must both mean "not asked": the flag may only ever
    // widen what the deterministic tier permits, never by omission.
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.replyToUser,
          args: {'message': 'Du liegst diese Woche knapp darunter.'},
        ),
      ],
      manager: manager,
    );
    expect(strategy.bannerRequested, isFalse);

    final explicitFalse = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
    );
    await explicitFalse.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.replyToUser,
          args: {'message': 'Noch nicht.', 'userAskedForBanner': false},
        ),
      ],
      manager: manager,
    );
    expect(explicitFalse.bannerRequested, isFalse);
  });

  test('a report with no aggregates to quote is left alone', () async {
    // An empty window has no mean, and an insufficientData report names the
    // gap. Demanding a number there would force the model to invent one.
    final ungated = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
    );
    await ungated.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'insufficientData',
            'oneLiner': 'No readings yet.',
            'report': {
              'tldr': 'No readings yet.',
              'currentPeriod': 'Nothing logged.',
              'rollingWindow': 'The window holds no observations.',
              'latestChange': '',
              'coverage': 'No coverage.',
              'nextActions': {'now': <Object?>[], 'later': <Object?>[]},
            },
          },
        ),
      ],
      manager: manager,
    );
    expect(ungated.reportStatus, GoalTrackStatus.insufficientData);
  });

  test('a status outside the enum is rejected in-conversation, so the '
      'report stays unset for the forced retry', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {'status': 'doomed', 'oneLiner': 'x', 'tldr': 'y'},
        ),
      ],
      manager: manager,
    );
    expect(strategy.hasReport, isFalse);
    expect(rejection(), contains('update_goal_report needs status'));
  });

  test('create_goal_ad builds a typed brief with preset fallbacks', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.createGoalAd,
          args: {
            'headline': 'Your shoes filed a missing person report.',
            'tagline': 'Six days. Zero gym.',
            'cta': 'Lace up now',
            'tone': 'nudge',
            'animation': 'typewriter',
            // No accent: the calm default must apply.
          },
        ),
      ],
      manager: manager,
    );
    final ad = strategy.createdAds.single;
    expect(ad.brief.headline, 'Your shoes filed a missing person report.');
    expect(ad.brief.tone, NudgeTone.nudge);
    expect(ad.brief.animation, NudgeBannerAnimation.typewriter);
    expect(ad.brief.accent, NudgeBannerAccent.calm);
    expect(ad.brief.cta, 'Lace up now');
  });

  test('an invented animation preset is rejected — the catalog is '
      'code-owned', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.createGoalAd,
          args: {'headline': 'x', 'tone': 'nudge', 'animation': 'explode'},
        ),
      ],
      manager: manager,
    );
    expect(strategy.createdAds, isEmpty);
    expect(rejection(), contains('animation'));
  });

  test('retire/rerun accept only adIds offered in FACTS', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          id: 'call-a',
          name: GoalAgentToolNames.retireGoalAd,
          args: {'adId': 'ad-known', 'reason': 'back on pace'},
        ),
        _call(
          id: 'call-b',
          name: GoalAgentToolNames.rerunGoalAd,
          args: {'adId': 'ad-hallucinated', 'reason': 'it was great'},
        ),
      ],
      manager: manager,
    );
    expect(strategy.retireRequests.single.adId, 'ad-known');
    expect(strategy.rerunRequests, isEmpty);
    expect(rejection(), contains('unknown adId'));
  });

  test('rerun rejects an active ad instead of acknowledging a no-op', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          id: 'retire-active',
          name: GoalAgentToolNames.retireGoalAd,
          args: {'adId': 'ad-known', 'reason': 'replace it'},
        ),
        _call(
          id: 'rerun-active',
          name: GoalAgentToolNames.rerunGoalAd,
          args: {'adId': 'ad-known', 'reason': 'run it again'},
        ),
      ],
      manager: manager,
    );

    expect(strategy.retireRequests, hasLength(1));
    expect(strategy.rerunRequests, isEmpty);
    expect(rejection(), contains('already active'));
    expect(
      strategy.unresolvedRejectedTools,
      contains(GoalAgentToolNames.rerunGoalAd),
    );
  });

  test('retire rejects a known ad that is not currently active', () async {
    final activeOnly = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-active', 'ad-reusable'},
      activeAdIds: const {'ad-active'},
    );

    await activeOnly.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.retireGoalAd,
          args: {'adId': 'ad-reusable', 'reason': 'replace it'},
        ),
      ],
      manager: manager,
    );

    expect(activeOnly.retireRequests, isEmpty);
    expect(rejection(), contains('is not active'));
  });

  test(
    'an accepted ad mutation does not erase a different rejection',
    () async {
      await withClock(
        Clock.fixed(DateTime.utc(2026, 8, 11, 12)),
        () => strategy.processToolCalls(
          toolCalls: [
            _call(
              id: 'bad-snooze',
              name: GoalAgentToolNames.snoozeGoalAd,
              args: {
                'adId': 'ad-known',
                'until': '2026-08-11T10:00:00Z',
                'reason': 'too late',
              },
            ),
            _call(
              id: 'valid-create',
              name: GoalAgentToolNames.createGoalAd,
              args: {
                'headline': 'Try again today.',
                'tone': 'nudge',
                'animation': 'steady',
              },
            ),
          ],
          manager: manager,
        ),
      );

      expect(strategy.createdAds, hasLength(1));
      expect(
        strategy.unresolvedRejectedTools,
        contains(GoalAgentToolNames.snoozeGoalAd),
      );
    },
  );

  test('a valid same-tool call cannot hide a rejection in its batch', () async {
    final now = DateTime.utc(2026, 8, 11, 12);
    await withClock(
      Clock.fixed(now),
      () => strategy.processToolCalls(
        toolCalls: [
          _call(
            id: 'invalid-snooze',
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'ad-known',
              'until': '2026-08-11T10:00:00Z',
              'reason': 'too late',
            },
          ),
          _call(
            id: 'valid-snooze',
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'ad-known',
              'until': '2026-08-12T10:00:00Z',
              'reason': 'tomorrow',
            },
          ),
        ],
        manager: manager,
      ),
    );

    expect(strategy.snoozeRequests, hasLength(1));
    expect(
      strategy.unresolvedRejectedTools,
      contains(GoalAgentToolNames.snoozeGoalAd),
    );
  });

  test('a corrected tool call in the next turn clears its rejection', () async {
    final now = DateTime.utc(2026, 8, 11, 12);
    await withClock(
      Clock.fixed(now),
      () async {
        await strategy.processToolCalls(
          toolCalls: [
            _call(
              id: 'invalid-snooze',
              name: GoalAgentToolNames.snoozeGoalAd,
              args: {
                'adId': 'ad-known',
                'until': '2026-08-11T10:00:00Z',
                'reason': 'too late',
              },
            ),
          ],
          manager: manager,
        );
        await strategy.processToolCalls(
          toolCalls: [
            _call(
              id: 'valid-snooze',
              name: GoalAgentToolNames.snoozeGoalAd,
              args: {
                'adId': 'ad-known',
                'until': '2026-08-12T10:00:00Z',
                'reason': 'tomorrow',
              },
            ),
          ],
          manager: manager,
        );
      },
    );

    expect(
      strategy.unresolvedRejectedTools,
      isNot(contains(GoalAgentToolNames.snoozeGoalAd)),
    );
  });

  test('snooze accepts any requested future instant for a known ad', () async {
    final now = DateTime.utc(2026, 8, 11, 12);
    await withClock(
      Clock.fixed(now),
      () => strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'ad-known',
              'until': '2026-08-12T08:30:00+02:00',
              'reason': 'user asked for tomorrow morning',
            },
          ),
        ],
        manager: manager,
      ),
    );

    final request = strategy.snoozeRequests.single;
    expect(request.adId, 'ad-known');
    expect(request.until, DateTime.utc(2026, 8, 12, 6, 30));
    expect(request.returnUtcOffsetMinutes, 120);
    expect(request.reason, 'user asked for tomorrow morning');
  });

  test('snooze requires both an ad id and a reason', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.snoozeGoalAd,
          args: {
            'adId': 'ad-known',
            'until': '2026-08-12T08:30:00Z',
            'reason': '   ',
          },
        ),
      ],
      manager: manager,
    );

    expect(strategy.snoozeRequests, isEmpty);
    expect(rejection(), contains('needs both adId and reason'));
  });

  test('identical snooze requests are accumulated only once', () async {
    final now = DateTime.utc(2026, 8, 11, 12);
    await withClock(
      Clock.fixed(now),
      () => strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'ad-known',
              'until': '2026-08-12T08:30:00+02:00',
              'reason': 'first request',
            },
          ),
          _call(
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'ad-known',
              'until': '2026-08-12T08:30:00+02:00',
              'reason': 'repeated request',
            },
          ),
        ],
        manager: manager,
      ),
    );

    expect(strategy.snoozeRequests, hasLength(1));
    expect(strategy.snoozeRequests.single.reason, 'first request');
  });

  test(
    'snooze rejects offsets outside the DateTime timezone contract',
    () async {
      await withClock(
        Clock.fixed(DateTime.utc(2026, 8, 11, 12)),
        () => strategy.processToolCalls(
          toolCalls: [
            _call(
              name: GoalAgentToolNames.snoozeGoalAd,
              args: {
                'adId': 'ad-known',
                'until': '2026-08-12T08:30:00+14:30',
                'reason': 'invalid offset',
              },
            ),
          ],
          manager: manager,
        ),
      );

      expect(strategy.snoozeRequests, isEmpty);
      expect(rejection(), contains('explicit UTC offset'));
    },
  );

  test('snooze rejects future timestamps without an explicit offset', () async {
    await withClock(
      Clock.fixed(DateTime.utc(2026, 8, 11, 12)),
      () => strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'ad-known',
              'until': '2026-08-12T08:30:00',
              'reason': 'ambiguous local time',
            },
          ),
        ],
        manager: manager,
      ),
    );

    expect(strategy.snoozeRequests, isEmpty);
    expect(rejection(), contains('explicit UTC offset'));
  });

  test('snooze rejects past deadlines and unknown ads', () async {
    await withClock(
      Clock.fixed(DateTime.utc(2026, 8, 11, 12)),
      () => strategy.processToolCalls(
        toolCalls: [
          _call(
            id: 'past',
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'ad-known',
              'until': '2026-08-11T11:59:00Z',
              'reason': 'past',
            },
          ),
          _call(
            id: 'unknown',
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'invented',
              'until': '2026-08-11T13:00:00Z',
              'reason': 'later',
            },
          ),
        ],
        manager: manager,
      ),
    );

    expect(strategy.snoozeRequests, isEmpty);
    expect(rejection(), contains('unknown adId'));
  });

  test('snooze rejects a known reusable ad that is not active', () async {
    final activeOnly = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-active', 'ad-reusable'},
      activeAdIds: const {'ad-active'},
    );

    await withClock(
      Clock.fixed(DateTime.utc(2026, 8, 11, 12)),
      () => activeOnly.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.snoozeGoalAd,
            args: {
              'adId': 'ad-reusable',
              'until': '2026-08-11T13:00:00Z',
              'reason': 'hide it',
            },
          ),
        ],
        manager: manager,
      ),
    );

    expect(activeOnly.snoozeRequests, isEmpty);
    expect(rejection(), contains('is not active'));
  });

  test('only ONE revision proposal per wake is accepted', () async {
    for (final (id, target) in [('call-a', 12000), ('call-b', 8000)]) {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            id: id,
            name: GoalAgentToolNames.proposeGoalRevision,
            args: {
              'changes': {'targetValue': target},
              'rationale': 'user asked',
            },
          ),
        ],
        manager: manager,
      );
    }
    expect(strategy.revisionProposals, hasLength(1));
    expect(strategy.revisionProposals.single.changes['targetValue'], 12000);
    expect(rejection(), contains('only one revision proposal'));
  });

  test('observations and unknown tools', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          id: 'call-a',
          name: GoalAgentToolNames.recordGoalObservation,
          args: {'note': 'User prefers roast-tone ads.'},
        ),
        _call(id: 'call-b', name: 'made_up_tool', args: {}),
      ],
      manager: manager,
    );
    expect(strategy.observations.single.text, 'User prefers roast-tone ads.');
    expect(rejection(), contains('unknown tool'));
  });

  test('an observation is critical only when the agent says so', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          id: 'call-a',
          name: GoalAgentToolNames.recordGoalObservation,
          args: {
            'note': 'Physio advised no steep routes.',
            'priority': 'critical',
          },
        ),
        _call(
          id: 'call-b',
          name: GoalAgentToolNames.recordGoalObservation,
          args: {'note': 'Prefers evening check-ins.', 'priority': 'urgent'},
        ),
      ],
      manager: manager,
    );
    expect(strategy.observations.map((o) => o.priority), [
      ObservationPriority.critical,
      ObservationPriority.routine,
    ]);
  });

  test('the continuation prompt never nags — a no-op wake stays legal '
      '(policy row P2)', () {
    expect(strategy.getContinuationPrompt(manager), isNull);
  });

  group('a reply that announces a call it did not make (ADR 0199)', () {
    Future<void> reply(List<String> announced) => strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.replyToUser,
          args: {
            'message': "Noted — I'll keep evenings in mind.",
            'announcedActions': announced,
          },
        ),
      ],
      manager: manager,
    );

    test('gets one turn to make it, and only one', () async {
      await reply([GoalAgentToolNames.recordGoalObservation]);

      expect(
        strategy.getContinuationPrompt(manager),
        goalAnnouncedActionsPrompt([GoalAgentToolNames.recordGoalObservation]),
      );
      expect(strategy.getContinuationPrompt(manager), isNull);
    });

    test('gets no turn when the call was made beside it', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            id: 'call-obs',
            name: GoalAgentToolNames.recordGoalObservation,
            args: {'note': 'Prefers evening check-ins.', 'priority': 'routine'},
          ),
        ],
        manager: manager,
      );
      await reply([GoalAgentToolNames.recordGoalObservation]);

      expect(strategy.getContinuationPrompt(manager), isNull);
    });

    test('still gets the turn when the call was rejected, since a rejected '
        'call was not made', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            id: 'call-obs',
            name: GoalAgentToolNames.recordGoalObservation,
            args: {'priority': 'routine'},
          ),
        ],
        manager: manager,
      );
      await reply([GoalAgentToolNames.recordGoalObservation]);

      expect(
        strategy.getContinuationPrompt(manager),
        goalAnnouncedActionsPrompt([GoalAgentToolNames.recordGoalObservation]),
      );
    });

    test('a fact that was not kept is not made', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            id: 'call-fact',
            name: GoalAgentToolNames.rememberGoalFact,
            args: <String, dynamic>{},
          ),
        ],
        manager: manager,
      );
      await reply([GoalAgentToolNames.rememberGoalFact]);

      expect(
        strategy.getContinuationPrompt(manager),
        goalAnnouncedActionsPrompt([GoalAgentToolNames.rememberGoalFact]),
      );
    });

    test('a batch that also recalled asks for both in its one turn', () async {
      final recalling = GoalAgentStrategy(
        domainLogger: domainLogger,
        syncService: syncService,
        agentId: 'goal-1',
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {},
        memorySearcher: (_) async => (ok: true, text: 'Nothing found.'),
      );
      await recalling.processToolCalls(
        toolCalls: [
          _call(
            id: 'call-search',
            name: GoalAgentToolNames.searchGoalMemory,
            args: {'query': 'evenings'},
          ),
          _call(
            name: GoalAgentToolNames.replyToUser,
            args: {
              'message': "I'll remember that.",
              'announcedActions': [GoalAgentToolNames.rememberGoalFact],
            },
          ),
        ],
        manager: manager,
      );

      expect(
        recalling.getContinuationPrompt(manager),
        '$goalMemoryContinuationPrompt\n\n'
        '${goalAnnouncedActionsPrompt([GoalAgentToolNames.rememberGoalFact])}',
      );
      expect(recalling.getContinuationPrompt(manager), isNull);
    });

    test('may be sent once more when it claimed what the wake could not '
        'do', () async {
      strategy.announcements.offered = {GoalAgentToolNames.replyToUser};
      await reply([GoalAgentToolNames.proposeGoalNextStep]);
      expect(
        strategy.getContinuationPrompt(manager),
        goalCorrectReplyPrompt([GoalAgentToolNames.proposeGoalNextStep]),
      );

      Future<void> again(String message) => strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.replyToUser,
            args: {
              'message': message,
            },
          ),
        ],
        manager: manager,
      );
      expect(
        strategy.replyToUser,
        isNull,
        reason: 'a wake that ends here must not send the claim',
      );
      await again('I have not added it yet.');
      expect(strategy.replyToUser, 'I have not added it yet.');

      await again('And another thing.');
      expect(strategy.replyToUser, 'I have not added it yet.');
    });

    test('takes the text said beside it back too, and keeps what is said '
        'after', () async {
      const claim = "I've put it on your list.";
      when(() => manager.messages).thenReturn([
        ChatMessage.assistant(content: claim),
      ]);
      strategy.announcements.offered = {GoalAgentToolNames.replyToUser};
      await reply([GoalAgentToolNames.proposeGoalNextStep]);
      strategy
        ..getContinuationPrompt(manager)
        ..recordFinalResponse(claim);
      expect(strategy.finalResponse, isNull);

      strategy.recordFinalResponse('I have not added it yet.');
      expect(strategy.finalResponse, 'I have not added it yet.');
    });

    test('a next step the wake did not offer is not queued', () async {
      strategy.announcements.offered = {GoalAgentToolNames.replyToUser};
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: GoalAgentToolNames.proposeGoalNextStep,
            args: {'title': 'Get a water bottle'},
          ),
        ],
        manager: manager,
      );

      expect(strategy.nextStepProposal, isNull);
      expect(
        strategy.unresolvedRejectedTools,
        isEmpty,
        reason: 'the reply is where the user is told',
      );
      await reply([GoalAgentToolNames.proposeGoalNextStep]);
      expect(
        strategy.getContinuationPrompt(manager),
        goalCorrectReplyPrompt([GoalAgentToolNames.proposeGoalNextStep]),
      );
    });

    test('keeps the banner the user asked for when it is sent again '
        'without saying so', () async {
      strategy.announcements.offered = {GoalAgentToolNames.replyToUser};
      Future<void> send(Map<String, Object?> args) => strategy.processToolCalls(
        toolCalls: [_call(name: GoalAgentToolNames.replyToUser, args: args)],
        manager: manager,
      );
      await send({
        'message': "It's on your list, and here comes your banner.",
        'userAskedForBanner': true,
        'announcedActions': [GoalAgentToolNames.proposeGoalNextStep],
      });
      strategy.getContinuationPrompt(manager);
      await send({'message': 'I have not added it yet.'});

      expect(strategy.bannerRequested, isTrue);
    });

    test('gets no turn for a banner tool the wake withheld', () async {
      strategy.announcements.offered = {GoalAgentToolNames.replyToUser};
      await reply([GoalAgentToolNames.createGoalAd]);

      expect(strategy.getContinuationPrompt(manager), isNull);
    });
  });

  test(
    'unparseable tool arguments are reported back, not crashed on',
    () async {
      await strategy.processToolCalls(
        toolCalls: [
          const ToolCall(
            id: 'call-raw',
            type: 'function',
            function: FunctionCall(
              name: GoalAgentToolNames.updateGoalReport,
              arguments: '{not json',
            ),
          ),
        ],
        manager: manager,
      );
      expect(strategy.hasReport, isFalse);
      expect(rejection(), contains('invalid arguments format'));
      verify(
        () => domainLogger.log(
          LogDomain.agentWorkflow,
          any(
            that: allOf(
              contains('Failed to parse tool call arguments'),
              contains('errorType=FormatException'),
            ),
          ),
          subDomain: 'GoalAgentStrategy',
          level: InsightLevel.warn,
        ),
      ).called(1);
      verifyNever(
        () => domainLogger.error(
          any(),
          any(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
          message: any(named: 'message'),
        ),
      );
    },
  );

  test('ad actions need both adId and reason; a changes payload must be an '
      'object', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          id: 'c1',
          name: GoalAgentToolNames.retireGoalAd,
          args: {'adId': 'ad-known', 'reason': '  '},
        ),
        _call(
          id: 'c2',
          name: GoalAgentToolNames.proposeGoalRevision,
          args: {'changes': 'make it easier', 'rationale': 'r'},
        ),
        _call(
          id: 'c3',
          name: GoalAgentToolNames.recordGoalObservation,
          args: {'note': '   '},
        ),
      ],
      manager: manager,
    );
    expect(strategy.retireRequests, isEmpty);
    expect(strategy.revisionProposals, isEmpty);
    expect(strategy.observations, isEmpty);
  });

  test('shouldContinue delegates to the manager and the final response '
      'keeps only non-empty text', () {
    when(manager.canContinue).thenReturn(true);
    expect(strategy.shouldContinue(manager), isTrue);
    strategy
      ..recordFinalResponse('')
      ..recordFinalResponse(null);
    expect(strategy.finalResponse, isNull);
    strategy.recordFinalResponse('Answered the user.');
    expect(strategy.finalResponse, 'Answered the user.');
  });

  group('search_goal_memory', () {
    late List<Map<String, dynamic>> asked;

    GoalAgentStrategy withRecall({GoalMemorySearcher? searcher}) =>
        GoalAgentStrategy(
          domainLogger: domainLogger,
          syncService: syncService,
          agentId: 'goal-1',
          threadId: 'thread-1',
          runKey: 'run-1',
          knownAdIds: const {},
          memorySearcher: searcher,
        );

    GoalMemorySearcher answering(String text, {bool ok = true}) =>
        (args) async {
          asked.add(args);
          return (ok: ok, text: text);
        };

    Future<void> search(GoalAgentStrategy recalling, {String id = 's1'}) =>
        recalling.processToolCalls(
          toolCalls: [
            _call(
              id: id,
              name: GoalAgentToolNames.searchGoalMemory,
              args: {'query': 'ice shelf'},
            ),
          ],
          manager: manager,
        );

    setUp(() => asked = []);

    test('answers with what was recalled, and takes exactly one more turn '
        'to read it', () async {
      final recalling = withRecall(
        searcher: answering('Found 1 memory match(es) for "ice shelf"'),
      );

      await search(recalling);

      expect(asked.single, {'query': 'ice shelf'});
      expect(rejection(), 'Found 1 memory match(es) for "ice shelf"');
      expect(
        recalling.getContinuationPrompt(manager),
        goalMemoryContinuationPrompt,
      );
      // One turn, not a loop: the next batch that recalls nothing stops.
      expect(recalling.getContinuationPrompt(manager), isNull);
      await recalling.processToolCalls(
        toolCalls: [
          _call(
            id: 'o1',
            name: GoalAgentToolNames.recordGoalObservation,
            args: {'note': 'Fog days are calm.'},
          ),
        ],
        manager: manager,
      );
      expect(recalling.getContinuationPrompt(manager), isNull);
    });

    test('a failed recall is an answer, never a rejection — it must not '
        'withhold the reply', () async {
      final recalling = withRecall(
        searcher: answering('Error: memory search failed.', ok: false),
      );

      await search(recalling);

      expect(rejection(), 'Error: memory search failed.');
      expect(recalling.unresolvedRejectedTools, isEmpty);
    });

    test('a wake makes at most $goalMemorySearchesPerWake recalls', () async {
      final recalling = withRecall(searcher: answering('hits'));

      for (var i = 0; i < goalMemorySearchesPerWake + 1; i++) {
        await search(recalling, id: 's$i');
      }

      expect(asked, hasLength(goalMemorySearchesPerWake));
      expect(rejection(), goalMemoryExhaustedAnswer);
      expect(recalling.unresolvedRejectedTools, isEmpty);
      // The exhausted answer is not a recall: nothing new to read.
      expect(recalling.getContinuationPrompt(manager), isNull);
    });

    test('a wake without recall says so instead of failing', () async {
      final recalling = withRecall();

      await search(recalling);

      expect(rejection(), goalMemoryUnavailableAnswer);
      expect(recalling.unresolvedRejectedTools, isEmpty);
      expect(recalling.getContinuationPrompt(manager), isNull);
    });
  });

  group('remember_goal_fact', () {
    GoalAgentStrategy remembering({String? userMessage}) => GoalAgentStrategy(
      domainLogger: domainLogger,
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      userMessage: userMessage,
    );

    Future<void> remember(
      GoalAgentStrategy strategy,
      Map<String, dynamic> args,
    ) => strategy.processToolCalls(
      toolCalls: [
        _call(name: GoalAgentToolNames.rememberGoalFact, args: args),
      ],
      manager: manager,
    );

    const stated = {
      'key': 'walks-after-dinner',
      'hook': 'Walks after dinner',
      'statement': 'I walk after dinner, never before.',
      'source': 'userStated',
    };

    const said = 'Remember: I walk after dinner, never before.';

    test(
      'a fact the user states in the message being answered is kept',
      () async {
        final strategy = remembering(userMessage: said);

        await remember(strategy, stated);

        expect(rejection(), goalFactKeptAnswer);
        final remembered = strategy.rememberedFacts.single;
        expect(remembered.fact.key, 'walks-after-dinner');
        expect(remembered.confirmed, isTrue);
        expect(strategy.unresolvedRejectedTools, isEmpty);
      },
    );

    test(
      'the same fact on a wake that answers no one is only proposed',
      () async {
        final strategy = remembering();

        await remember(strategy, stated);

        expect(rejection(), goalFactProposedAnswer);
        expect(strategy.rememberedFacts.single.confirmed, isFalse);
      },
    );

    test(
      'a fact the user did not say is proposed, even labelled as theirs',
      () async {
        final strategy = remembering(userMessage: 'ok, thanks');

        await remember(strategy, stated);

        expect(rejection(), goalFactProposedAnswer);
        expect(strategy.rememberedFacts.single.confirmed, isFalse);
      },
    );

    test(
      'an inferred fact is proposed even while answering the user',
      () async {
        final strategy = remembering(userMessage: said);

        await remember(strategy, {...stated, 'source': 'agentInferred'});

        expect(rejection(), goalFactProposedAnswer);
      },
    );

    test('a malformed fact is answered, not rejected, and nothing is '
        'kept', () async {
      final strategy = remembering(userMessage: said);

      await remember(strategy, {...stated, 'hook': ' '});

      expect(rejection(), startsWith('Not remembered:'));
      expect(strategy.rememberedFacts, isEmpty);
      expect(strategy.unresolvedRejectedTools, isEmpty);
    });
  });

  group('the reflection on unreflected check-ins', () {
    GoalAgentStrategy reflecting({required bool required}) => GoalAgentStrategy(
      domainLogger: domainLogger,
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      unreflectedCheckInIds: required ? const {'ridge', 'shelf'} : const {},
    );

    Map<String, dynamic> report({
      String reflection = '',
      List<String>? cited,
    }) => {
      'status': 'onTrack',
      'oneLiner': 'Five check-ins this week.',
      'report': {
        'tldr': 'The question moved from whether to go to when.',
        'reflection': reflection,
        'reflectedCheckIns': ?cited,
        'currentPeriod': "Today's check-in is in.",
        'rollingWindow': '73 minutes over the last 7 days.',
        'latestChange': '',
        'coverage': '',
        'nextActions': {'now': <Object>[], 'later': <Object>[]},
      },
    };

    Future<GoalAgentStrategy> submit(
      GoalAgentStrategy target,
      Map<String, dynamic> args,
    ) async {
      await target.processToolCalls(
        toolCalls: [
          _call(name: GoalAgentToolNames.updateGoalReport, args: args),
        ],
        manager: manager,
      );
      return target;
    }

    test('is refused empty when FACTS carry check-ins the report has not '
        'answered, and the rejection says why', () async {
      final target = await submit(reflecting(required: true), report());

      expect(target.hasReport, isFalse);
      // Both rules at once: the wake's one forced retry must not be spent
      // learning the second.
      expect(
        rejection(),
        allOf(
          contains('broke 2 rules'),
          contains('reflection slot must engage'),
          contains('reflectedCheckIns must name'),
          contains('ridge, shelf'),
        ),
      );
    });

    test('is refused when it names none of the new check-ins, and the '
        'rejection lists the ones it may name', () async {
      for (final cited in [
        null,
        <String>[],
        ['monday-old'],
        ['  '],
      ]) {
        final target = await submit(
          reflecting(required: true),
          report(
            reflection: 'Keep going, you are doing well.',
            cited: cited,
          ),
        );

        expect(target.hasReport, isFalse, reason: '$cited');
        expect(
          rejection(),
          allOf(contains('reflectedCheckIns'), contains('ridge, shelf')),
        );
      }
    });

    test(
      'is accepted naming one of them, and hands on what it named',
      () async {
        final target = await submit(
          reflecting(required: true),
          report(
            reflection: 'You said the ice shelf feels exposed.',
            cited: [' shelf ', 'shelf', 'monday-old'],
          ),
        );

        expect(target.hasReport, isTrue);
        // Trimmed and de-duplicated; which ids count is the workflow's call.
        expect(target.reportReflectedCheckIns, ['shelf', 'monday-old']);
      },
    );

    test('a list written beside the report is taken from there', () async {
      final args = report(reflection: 'You said the ridge is next.');
      args['reflectedCheckIns'] = ['ridge'];
      final target = await submit(reflecting(required: true), args);

      expect(target.hasReport, isTrue);
      expect(target.reportReflectedCheckIns, ['ridge']);
    });

    test('is accepted when it engages, and leads the composed body', () async {
      final target = await submit(
        reflecting(required: true),
        report(
          reflection: 'You said the ice shelf feels exposed.',
          cited: ['shelf'],
        ),
      );

      expect(target.hasReport, isTrue);
      expect(
        target.reportContent,
        startsWith('You said the ice shelf feels exposed.'),
      );
      expect(
        target.reportSections?['reflection'],
        'You said the ice shelf feels exposed.',
      );
    });

    test('may stay empty on a wake with nothing new to answer', () async {
      final target = await submit(reflecting(required: false), report());

      expect(target.hasReport, isTrue);
      expect(target.reportSections?.containsKey('reflection'), isFalse);
    });

    test('is judged with the other rules in one rejection, even when the '
        'strict parser refused the report', () async {
      final incomplete = report();
      (incomplete['report'] as Map<String, dynamic>).remove('rollingWindow');
      final target = await submit(reflecting(required: true), incomplete);

      expect(target.hasReport, isFalse);
      final error = rejection();
      expect(error, contains('broke 3 rules'));
      expect(error, contains('sinceLastReport'));
      expect(error, contains('reflectedCheckIns must name'));
    });

    test(
      'is prose like any other slot: a status token in it is refused',
      () async {
        final target = await submit(
          reflecting(required: false),
          report(reflection: 'Your check-ins read as onTrack to me.'),
        );

        // `onTrack` is lower camel case but not all lowercase, so it counts as
        // an unmistakable field value.
        expect(target.hasReport, isFalse);
        expect(rejection(), contains('Your check-ins read as onTrack to me.'));
      },
    );
  });

  group('propose_goal_next_step (ADR 0194)', () {
    Future<void> propose(Map<String, dynamic> args, {String id = 'call-n'}) =>
        strategy.processToolCalls(
          toolCalls: [
            _call(
              name: GoalAgentToolNames.proposeGoalNextStep,
              args: args,
              id: id,
            ),
          ],
          manager: manager,
        );

    test(
      'keeps one validated proposal per wake and refuses a second',
      () async {
        await propose({'title': ' Buy running shoes ', 'due': '2027-01-09'});
        expect(strategy.nextStepProposal, (
          title: 'Buy running shoes',
          due: DateTime(2027, 1, 9),
        ));

        await propose({'title': 'Sign up for the race'}, id: 'call-n2');
        expect(strategy.nextStepProposal?.title, 'Buy running shoes');
        expect(rejection(), contains('at most once per wake'));
      },
    );

    test('refuses a malformed proposal without keeping it', () async {
      await propose({'title': 'Buy running shoes', 'due': 'next week'});
      expect(strategy.nextStepProposal, isNull);
      expect(rejection(), contains('"due"'));

      await propose({'title': ''}, id: 'call-n2');
      expect(strategy.nextStepProposal, isNull);
      expect(rejection(), contains('"title"'));
    });
  });

  group('propose_goal_habit (ADR 0215)', () {
    GoalAgentStrategy strategyWith(GoalHabitAsk? ask) => GoalAgentStrategy(
      domainLogger: domainLogger,
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      habitAsk: ask,
    );

    Future<void> propose(GoalAgentStrategy on, Map<String, dynamic> args) =>
        on.processToolCalls(
          toolCalls: [
            _call(
              name: GoalAgentToolNames.proposeGoalHabit,
              args: args,
              id: 'call-p',
            ),
          ],
          manager: manager,
        );

    test(
      'keeps the habit, and an unusable call has to be made again',
      () async {
        final on = strategyWith(
          GoalHabitAsk(
            said: 'at least one PR a day',
            today: DateTime(2027, 3, 4),
            ledger: () async => const ProposalLedger(open: [], resolved: []),
          ),
        );
        await propose(on, {'countQuote': ''});
        expect(
          on.unresolvedRejectedTools,
          {GoalAgentToolNames.proposeGoalHabit},
        );

        await propose(on, {
          'title': 'Open a PR',
          'timesPerWeek': 7,
          'countQuote': 'at least one PR a day',
        });
        expect(on.unresolvedRejectedTools, isEmpty);
        expect(on.habitAsk!.proposals.single.title, 'Open a PR');
      },
    );

    test('a wake that cannot propose habits says so instead of failing the '
        'turn', () async {
      final on = strategyWith(null);
      await propose(on, {'title': 'Open a PR', 'timesPerWeek': 7});
      expect(on.unresolvedRejectedTools, isEmpty);
    });
  });

  group('propose_goal_habit_done (ADR 0201)', () {
    // Wednesday, 2027-03-03 is done; the other three days are open.
    GoalAgentStrategy withHabitDays() => GoalAgentStrategy(
      domainLogger: domainLogger,
      syncService: syncService,
      agentId: 'goal-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
      habitDays: goalHabitDays(
        criteria: const GoalCriterion.habit(
          criterionId: 'walk',
          habitId: 'habit-walk',
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 5,
          title: 'Evening walk',
        ),
        recorded: {
          'habit-walk': (
            outcomes: {DateTime.utc(2027, 3, 3): HabitCompletionType.success},
            closed: const {},
            isMedicine: false,
          ),
        },
        names: const {},
        proposals: const [],
        now: DateTime(2027, 3, 4, 21),
      ),
    );

    Future<void> propose(
      GoalAgentStrategy on,
      Map<String, dynamic> args, {
      String id = 'call-h',
    }) => on.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.proposeGoalHabitDone,
          args: args,
          id: id,
        ),
      ],
      manager: manager,
    );

    test('keeps a proposal for each open day the user named, and tells the '
        'model none of it is recorded yet', () async {
      final on = withHabitDays();

      await propose(on, {'criterionId': 'walk', 'day': '2027-03-02'});
      await propose(
        on,
        {'criterionId': 'walk', 'day': '2027-03-01'},
        id: 'call-h2',
      );

      expect(on.habitDoneProposals, [
        (
          criterionId: 'walk',
          habitId: 'habit-walk',
          title: 'Evening walk',
          day: DateTime(2027, 3, 2),
        ),
        (
          criterionId: 'walk',
          habitId: 'habit-walk',
          title: 'Evening walk',
          day: DateTime(2027, 3),
        ),
      ]);
      expect(
        rejection(),
        'Proposed for the user to accept on the goal page; not recorded yet.',
      );
    });

    test('the same habit and day twice is one proposal', () async {
      final on = withHabitDays();

      await propose(on, {'criterionId': 'walk', 'day': '2027-03-02'});
      await propose(
        on,
        {'criterionId': 'walk', 'day': '2027-03-02'},
        id: 'call-h2',
      );

      expect(on.habitDoneProposals, hasLength(1));
    });

    test('refuses a day that is not open, a day it was not shown and a '
        'habit the goal does not have, keeping nothing', () async {
      final on = withHabitDays();

      await propose(on, {'criterionId': 'walk', 'day': '2027-03-03'});
      expect(rejection(), contains('2027-03-03 is "done"'));

      await propose(
        on,
        {'criterionId': 'walk', 'day': '2027-02-20'},
        id: 'call-h2',
      );
      expect(rejection(), contains('one of the days FACTS habitDays lists'));

      await propose(
        on,
        {'criterionId': 'run', 'day': '2027-03-02'},
        id: 'call-h3',
      );
      expect(rejection(), contains('must be a habit of this goal'));

      expect(on.habitDoneProposals, isEmpty);
    });

    test('on a wake that was shown no habit days it says so honestly '
        'instead of proposing blind', () async {
      await propose(strategy, {'criterionId': 'walk', 'day': '2027-03-02'});

      expect(strategy.habitDoneProposals, isEmpty);
      expect(
        rejection(),
        allOf(
          contains('no habit that can be marked done from here'),
          contains('Tell the user so'),
        ),
      );
      // Answered, not left as a rejected tool: an interactive turn with one
      // unresolved fails and discards the reply that tells the user so.
      expect(strategy.unresolvedRejectedTools, isEmpty);
      // And not counted as made, so a reply claiming the check-off is still
      // caught.
      strategy.announcements
        ..offered = {GoalAgentToolNames.proposeGoalHabitDone}
        ..announced = [GoalAgentToolNames.proposeGoalHabitDone];
      expect(
        strategy.announcements.continuationPrompt(),
        contains(GoalAgentToolNames.proposeGoalHabitDone),
      );
    });
  });

  group("the read's blocks (ADR 0201)", () {
    Future<void> report(Object? blocks) => strategy.processToolCalls(
      toolCalls: [
        _call(
          name: GoalAgentToolNames.updateGoalReport,
          args: {
            'status': 'onTrack',
            'oneLiner': 'Three walks this week.',
            'tldr': 'Three of five walks are done.',
            'blocks': ?blocks,
          },
        ),
      ],
      manager: manager,
    );

    test('are kept with the report, for this goal', () async {
      await report([
        {'kind': 'callout', 'tone': 'celebrate', 'text': 'Three in a row.'},
        {'kind': 'progress'},
      ]);

      expect(strategy.hasReport, isTrue);
      expect(strategy.reportBlocks, [
        (
          component: GoalBlockComponents.callout,
          goalId: 'goal-1',
          text: 'Three in a row.',
          tone: 'celebrate',
        ),
        (
          component: GoalBlockComponents.progress,
          goalId: 'goal-1',
          text: null,
          tone: null,
        ),
      ]);
    });

    test('a report without blocks is still a report: words alone', () async {
      await report(null);

      expect(strategy.hasReport, isTrue);
      expect(strategy.reportBlocks, isEmpty);
    });

    test('a block the card could not draw at a glance refuses the report, '
        'with the reason', () async {
      await report([
        {'kind': 'callout', 'tone': 'celebrate', 'text': 'x' * 200},
      ]);

      expect(strategy.hasReport, isFalse);
      expect(strategy.reportBlocks, isEmpty);
      expect(rejection(), contains('at most 120 characters'));
    });

    test('a status name in a callout refuses the report, as it does in '
        'every other line the user reads', () async {
      await report([
        {'kind': 'callout', 'tone': 'nudge', 'text': 'Your goal is offTrack.'},
      ]);

      expect(strategy.hasReport, isFalse);
      expect(
        rejection(),
        allOf(
          contains('"offTrack" is a status field value, not prose'),
          contains('Your goal is offTrack.'),
        ),
      );
    });
  });

  group('ask_goal_question (ADR 0146)', () {
    Future<void> ask(Map<String, dynamic> args, {String id = 'call-q'}) =>
        strategy.processToolCalls(
          toolCalls: [
            _call(name: GoalAgentToolNames.askGoalQuestion, args: args, id: id),
          ],
          manager: manager,
        );

    test(
      'keeps one validated question per wake and refuses a second',
      () async {
        await ask({
          'question': 'Did you scout the ridge?',
          'banner': {
            'headline': 'A question about your week',
            'tone': 'encourage',
            'animation': 'steady',
          },
        });
        expect(strategy.question?.question, 'Did you scout the ridge?');
        expect(strategy.question?.banner?.tone, NudgeTone.encourage);

        await ask({'question': 'And another?'}, id: 'call-q2');
        expect(strategy.question?.question, 'Did you scout the ridge?');
        expect(rejection(), contains('at most once'));
      },
    );

    test('refuses a malformed question without keeping it', () async {
      await ask({
        'question': 'Hi?',
        'banner': {'headline': 'Hey', 'tone': 'roast', 'animation': 'steady'},
      });
      expect(strategy.question, isNull);
      expect(rejection(), contains('never roasts'));
    });
  });
}
