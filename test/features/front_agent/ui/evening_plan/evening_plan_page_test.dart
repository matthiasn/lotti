import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/agents/ui/chat/agent_chat_view.dart';
import 'package:lotti/features/agents/ui/chat/agent_typing_indicator.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/ai_consumption/ui/widgets/ai_cost_indicator.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_turn.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_service.dart';
import 'package:lotti/features/daily_os_next/state/capture_controller.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_providers.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_cards.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_glance_cards.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_summary_cards.dart';
import 'package:lotti/features/front_agent/ui/evening_plan/evening_plan_page.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/utils/daily_os_preferences_keys.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';
import '../../../ai_consumption/test_utils.dart';

// A Saturday.
final _day = DateTime(2024, 3, 16);
final _confirmedAt = DateTime(2024, 3, 15, 21, 5);

const _tax = EveningPlanItem(id: 'tax', title: 'Tax return', taskId: 'task-1');
const _dentist = EveningPlanItem(id: 'dentist', title: 'Call the dentist');
const _run = EveningPlanItem(id: 'goal:run', title: 'Run', goalId: 'run');

EveningPlanEntity _entity(EveningPlanData data) =>
    AgentDomainEntity.eveningPlan(
      id: eveningPlanEntityId(dayAgentIdForDate(_day)),
      agentId: dailyOsPlannerAgentId,
      dayId: dayAgentIdForDate(_day),
      data: data,
      createdAt: _confirmedAt,
      updatedAt: _confirmedAt,
      vectorClock: null,
    ) as EveningPlanEntity;

void main() {
  setUpAll(registerAllFallbackValues);

  late MockEveningPlanService service;
  late MockEveningPlanPrompts prompts;
  late MockSettingsDb settingsDb;
  late MockGoalFollowService follows;
  late EveningPlanData opened;
  late EveningPlanContext planContext;
  late Map<String, String?> stored;
  late List<EveningPlanData> saved;
  late List<EveningPlanData> confirmed;

  setUp(() {
    service = MockEveningPlanService();
    prompts = MockEveningPlanPrompts();
    settingsDb = MockSettingsDb();
    follows = MockGoalFollowService();
    stored = {};
    saved = [];
    confirmed = [];
    planContext = EveningPlanContext(
      appointments: [
        (
          title: 'Team sync',
          start: DateTime(2024, 3, 16, 10),
          end: DateTime(2024, 3, 16, 11),
        ),
      ],
      suggestions: const [_run],
    );
    opened = EveningPlanData(
      planDate: _day,
      sessionId: 'session-1',
      freeMinutes: 240,
      candidates: const [_tax, _dentist],
      carryOvers: const [EveningCarryOver(id: 'left', title: 'Old report')],
    );
    when(
      () => service.open(any()),
    ).thenAnswer((_) async => (plan: opened, context: planContext));
    when(() => service.save(any())).thenAnswer((invocation) async {
      final plan = invocation.positionalArguments.single as EveningPlanData;
      saved.add(plan);
      return _entity(plan);
    });
    when(() => service.confirm(any())).thenAnswer((invocation) async {
      final plan = invocation.positionalArguments.single as EveningPlanData;
      confirmed.add(plan);
      return plan.copyWith(confirmedAt: _confirmedAt);
    });
    when(() => prompts.onDraftLeft(any())).thenAnswer((_) async {});
    when(() => prompts.setUp()).thenAnswer((_) async {});
    when(() => settingsDb.itemsByKeys(any())).thenAnswer((_) async => stored);
    when(() => settingsDb.saveSettingsItem(any(), any())).thenAnswer((
      invocation,
    ) async {
      stored[invocation.positionalArguments.first as String] =
          invocation.positionalArguments.last as String;
      return 1;
    });
    when(() => follows.followedGoal(any())).thenAnswer((_) async => null);
  });

  tearDown(() => nav_service.beamToNamedOverride = null);

  void stubAnswer(
    FutureOr<EveningPlanTurnResult> Function(EveningPlanData plan) answer,
  ) {
    when(
      () => service.answer(
        plan: any(named: 'plan'),
        context: any(named: 'context'),
        text: any(named: 'text'),
      ),
    ).thenAnswer(
      (invocation) async =>
          answer(invocation.namedArguments[#plan] as EveningPlanData),
    );
  }

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    Widget page = const _Page(),
  }) async {
    // Tall enough that the lazily built thread builds every turn.
    tester.view
      ..physicalSize = const Size(800, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      makeTestableWidget2(
        page,
        overrides: [
          eveningPlanServiceProvider.overrideWithValue(service),
          eveningPlanPromptsProvider.overrideWithValue(prompts),
          settingsDbProvider.overrideWithValue(settingsDb),
          goalFollowServiceProvider.overrideWithValue(follows),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          captureControllerProvider.overrideWith(FakeCaptureController.new),
          agentRunConsumptionTotalsProvider.overrideWith(
            (ref, run) => Stream.value(
              makeConsumptionTotals(
                callCount: run.runKey == 'session-1' ? 2 : 0,
                totalTokens: 2000,
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    return tester.element(find.byType(Scaffold).first).messages;
  }

  /// The chat bubble that says [text], or whose words [matcher] fits.
  Finder bubble(Object matcher) => find.descendant(
    of: find.byType(AgentChatView),
    matching: find.byWidgetPredicate((widget) {
      final text = switch (widget) {
        RichText(:final text) => text.toPlainText(),
        _ => null,
      };
      return text != null &&
          (matcher is String
              ? text == matcher
              : (matcher as Matcher).matches(text, {}));
    }),
  );

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(ValueKey(key));
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await tester.pump();
    await tester.pump();
  }

  Future<void> say(WidgetTester tester, String words) async {
    final messages = tester.element(find.byType(EveningPlanPage)).messages;
    final field = find.descendant(
      of: find.byType(AgentChatView),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, words);
    await tester.pump();
    await tester.tap(findMaterialTooltip(messages.chatInputSendTooltip));
    await tester.pump();
  }

  testWidgets('opens on the broad question, with the way straight to the '
      'cards and what the session has cost', (tester) async {
    final messages = await pump(tester);

    expect(
      find.text(messages.dailyOsEveningPlanPageTitle('Saturday')),
      findsOneWidget,
    );
    expect(
      bubble(messages.dailyOsEveningPlanOpener('Saturday')),
      findsOneWidget,
    );
    expect(find.text(messages.dailyOsEveningPlanSkipToCards), findsOneWidget);
    // One question at a time: no card before the opener is answered.
    expect(find.byType(EveningPlanLeftoversCard), findsNothing);
    expect(find.byType(EveningPlanMustDoCard), findsNothing);
    expect(
      tester
          .widget<AiCostIndicator>(find.byType(AiCostIndicator))
          .totals
          .callCount,
      2,
    );
  });

  testWidgets('a whole plan is made by taps alone, one card at a time, and '
      'nothing is confirmed before Save', (tester) async {
    final messages = await pump(tester);

    await tester.tap(find.text(messages.dailyOsEveningPlanSkipToCards));
    await tester.pump();
    await tester.pump();
    expect(find.byType(EveningPlanLeftoversCard), findsOneWidget);
    expect(find.byType(EveningPlanMustDoCard), findsNothing);

    await tester.tap(find.text(messages.dailyOsEveningPlanLeftoverTomorrow));
    await tester.pump();
    await tester.pump();

    // Answered: the card folds to one line and the next question comes.
    expect(find.byType(EveningPlanLeftoversCard), findsNothing);
    expect(
      find.byKey(const ValueKey('evening_plan_answered_leftovers')),
      findsOneWidget,
    );
    // The must-do is asked beside the day it has to fit in.
    expect(bubble(messages.dailyOsEveningPlanMustDoQuestion), findsOneWidget);
    final dayShape = find.byType(EveningPlanDayShape);
    expect(
      find.descendant(of: dayShape, matching: find.text('Team sync')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: dayShape,
        matching: find.text(messages.dailyOsEveningPlanSpaceFree('4h')),
      ),
      findsOneWidget,
    );
    // The leftover kept for tomorrow is a candidate now, beside the opener's
    // own and the goal that needs attention.
    expect(
      find.byKey(const ValueKey('evening_plan_must_do_left')),
      findsOneWidget,
    );
    expect(
      find.text('Run · ${messages.dailyOsEveningPlanChipGoal}'),
      findsOneWidget,
    );

    await tapKey(tester, 'evening_plan_must_do_tax');
    expect(find.byType(EveningPlanMustDoCard), findsNothing);
    expect(
      bubble(messages.dailyOsEveningPlanEstimateQuestion('Tax return')),
      findsOneWidget,
    );

    await tapKey(tester, 'evening_plan_estimate_60');
    expect(find.byType(EveningPlanFurtherCard), findsOneWidget);

    await tapKey(tester, 'evening_plan_further_dentist');
    await tapKey(tester, 'evening_plan_further_done');
    await tapKey(tester, 'evening_plan_estimate_30');
    expect(find.byType(EveningPlanStartCard), findsOneWidget);

    await tapKey(
      tester,
      'evening_plan_cue_${messages.dailyOsEveningPlanCueAfter('Team sync')}',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('evening_plan_first_step')),
        matching: find.byType(TextField),
      ),
      'Open the folder',
    );
    await tester.pump();
    await tapKey(tester, 'evening_plan_start_done');

    // The read-back, then one button.
    expect(find.byType(EveningPlanConfirmCard), findsOneWidget);
    expect(
      bubble(
        [
          messages.dailyOsEveningPlanReadBackMustDo(
            'Tax return',
            messages.dailyOsEveningPlanCueAfter('Team sync'),
            'Open the folder',
          ),
          messages.dailyOsEveningPlanReadBackFurther('Call the dentist'),
          messages.dailyOsEveningPlanReadBackTotal('1h 30m', '4h'),
        ].join(' '),
      ),
      findsOneWidget,
    );
    // Each card answered folded to its line as the chat went on.
    for (final step in ['leftovers', 'mustDo', 'furtherItems', 'startCue']) {
      expect(
        find.byKey(ValueKey('evening_plan_answered_$step')),
        findsOneWidget,
        reason: step,
      );
    }
    expect(confirmed, isEmpty);
    expect(saved, isNotEmpty);

    await tapKey(tester, 'evening_plan_save');

    final plan = confirmed.single;
    expect(plan.items.map((item) => (item.title, item.estimateMinutes)), [
      ('Tax return', 60),
      ('Call the dentist', 30),
    ]);
    expect(plan.mustDo!.firstStep, 'Open the folder');
    expect(plan.carryOvers.single.decision, EveningCarryOverDecision.tomorrow);
    // The chat is over: the page is the day's plan now.
    expect(find.byType(EveningPlanDayView), findsOneWidget);
    expect(find.byType(EveningPlanConfirmCard), findsNothing);
    expect(bubble(messages.dailyOsEveningPlanOpener('Saturday')), findsNothing);
  });

  testWidgets('an answered card opens again from its line', (tester) async {
    opened = opened
        .copyWith(openerDone: true, carryOvers: const [])
        .askOpenCard()
        .copyWith(items: [_tax.copyWith(estimateMinutes: 60)]);
    final messages = await pump(tester);
    expect(find.byType(EveningPlanMustDoCard), findsNothing);
    expect(find.byType(EveningPlanFurtherCard), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('evening_plan_answered_mustDo')),
        matching: find.text(messages.dailyOsEveningPlanChange),
      ),
    );
    await tester.pump();

    expect(find.byType(EveningPlanMustDoCard), findsOneWidget);
    expect(
      find.byKey(const ValueKey('evening_plan_answered_mustDo')),
      findsNothing,
    );
    // The card further down is still waiting for its answer.
    expect(find.byType(EveningPlanFurtherCard), findsOneWidget);
  });

  testWidgets('a day without appointments or known working hours says so '
      'and reads the total alone', (tester) async {
    planContext = const EveningPlanContext();
    opened = opened
        .copyWith(
          openerDone: true,
          freeMinutes: null,
          carryOvers: const [],
        )
        .askOpenCard()
        .copyWith(
          furtherItemsDone: true,
          items: [
            _tax.copyWith(
              estimateMinutes: 60,
              startCue: 'After coffee',
              firstStep: 'Open the folder',
            ),
          ],
        );
    final messages = await pump(tester);

    final dayShape = find.byType(EveningPlanDayShape);
    expect(
      find.descendant(
        of: dayShape,
        matching: find.text(
          messages.dailyOsEveningPlanSpaceNoAppointments('Saturday'),
        ),
      ),
      findsOneWidget,
    );
    expect(
      bubble(endsWith(messages.dailyOsEveningPlanBudgetNoFree('1h'))),
      findsWidgets,
    );
  });

  testWidgets('a leftover made from a task opens it, and the card opened '
      'again closes on its Done', (tester) async {
    opened = opened
        .copyWith(openerDone: true)
        .askOpenCard()
        .copyWith(
          carryOvers: const [
            EveningCarryOver(
              id: 'left',
              title: 'Old report',
              taskId: 'task-7',
              decision: EveningCarryOverDecision.tomorrow,
            ),
          ],
        );
    final routes = <String>[];
    nav_service.beamToNamedOverride = routes.add;
    final messages = await pump(tester);
    expect(find.byType(EveningPlanLeftoversCard), findsNothing);

    final change = find.descendant(
      of: find.byKey(const ValueKey('evening_plan_answered_leftovers')),
      matching: find.text(messages.dailyOsEveningPlanChange),
    );
    await tester.ensureVisible(change);
    await tester.pump();
    await tester.tap(change);
    await tester.pump();
    final leftover = find.descendant(
      of: find.byType(EveningPlanLeftoversCard),
      matching: find.text('Old report'),
    );
    await tester.ensureVisible(leftover);
    await tester.pump();
    await tester.tap(leftover);
    expect(routes, ['/tasks/task-7']);

    await tester.ensureVisible(find.text(messages.doneButton));
    await tester.pump();
    await tester.tap(find.text(messages.doneButton));
    await tester.pump();
    expect(find.byType(EveningPlanLeftoversCard), findsNothing);
    expect(find.byType(EveningPlanMustDoCard), findsOneWidget);
  });

  testWidgets('two appointments of one title are one start cue', (
    tester,
  ) async {
    planContext = EveningPlanContext(
      appointments: [
        for (final hour in [10, 15])
          (
            title: 'Team sync',
            start: DateTime(2024, 3, 16, hour),
            end: DateTime(2024, 3, 16, hour + 1),
          ),
      ],
    );
    opened = opened.copyWith(
      openerDone: true,
      furtherItemsDone: true,
      carryOvers: const [],
      items: [_tax.copyWith(estimateMinutes: 60)],
    );
    final messages = await pump(tester);

    expect(find.byType(EveningPlanStartCard), findsOneWidget);
    expect(
      find.text(messages.dailyOsEveningPlanCueAfter('Team sync')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the back arrow leaves the page', (tester) async {
    await pump(tester, page: const _Launcher());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final messages = tester.element(find.byType(EveningPlanPage)).messages;

    await tester.tap(findMaterialTooltip(messages.dailyOsNextDayBack));
    await tester.pumpAndSettle();

    expect(find.byType(EveningPlanPage), findsNothing);
  });

  testWidgets('a draft opens where it was left, with what was said outside '
      'the cards where it was said', (tester) async {
    opened = opened.copyWith(
      openerDone: true,
      carryOvers: const [],
      turns: const [
        EveningPlanTurn(
          step: 'opener',
          text: 'The tax return has to happen',
          fromUser: true,
        ),
        EveningPlanTurn(step: 'opener', text: 'Noted.', fromUser: false),
      ],
    );
    await pump(tester);

    expect(find.byType(EveningPlanMustDoCard), findsOneWidget);
    final user = bubble('The tax return has to happen');
    final agent = bubble('Noted.');
    expect(user, findsOneWidget);
    expect(agent, findsOneWidget);
    // The user's words on the right, the agent's under them on the left.
    expect(
      tester.getTopRight(user).dx,
      greaterThan(tester.getTopRight(agent).dx),
    );
    expect(tester.getTopLeft(user).dy, lessThan(tester.getTopLeft(agent).dy));
  });

  group('a typed answer', () {
    testWidgets('goes to the model while the composer waits, and what it '
        'fills moves the chat on', (tester) async {
      final answer = Completer<EveningPlanTurnResult>();
      stubAnswer((_) => answer.future);
      final messages = await pump(tester);

      await say(tester, 'Tax return, about an hour');

      expect(
        find.byType(AgentTypingIndicator),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byType(AgentChatView),
                matching: find.byType(TextField),
              ),
            )
            .enabled,
        isFalse,
      );

      answer.complete(
        EveningPlanTurnResult(
          plan: opened.copyWith(
            openerDone: true,
            carryOvers: const [],
            items: [_tax.copyWith(estimateMinutes: 60)],
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(AgentTypingIndicator), findsNothing);
      // Must-do and its estimate were both said: those two cards are skipped.
      expect(find.byType(EveningPlanMustDoCard), findsNothing);
      expect(find.byType(EveningPlanEstimateCard), findsNothing);
      expect(find.byType(EveningPlanFurtherCard), findsOneWidget);
      expect(find.text('Tax return, about an hour'), findsNothing);
      expect(
        find.text(messages.dailyOsEveningPlanComposerHint),
        findsOneWidget,
      );
    });

    testWidgets('draws the cards the agent picked under its words, and a '
        'quick reply answers in its words', (tester) async {
      final said = <String>[];
      when(
        () => service.answer(
          plan: any(named: 'plan'),
          context: any(named: 'context'),
          text: any(named: 'text'),
        ),
      ).thenAnswer((invocation) async {
        said.add(invocation.namedArguments[#text] as String);
        final plan = invocation.namedArguments[#plan] as EveningPlanData;
        return EveningPlanTurnResult(
          plan: plan
              .copyWith(
                openerDone: true,
                carryOvers: const [],
                items: [_tax.copyWith(estimateMinutes: 60)],
              )
              .addTurn(
                step: EveningPlanStep.furtherItems,
                text: 'Tax return it is. Anything else?',
                fromUser: false,
                parts: [
                  eveningPlanPart(EveningPlanParts.planSoFar),
                  eveningPlanPart(EveningPlanParts.moreItems),
                  eveningPlanPart(EveningPlanParts.quickReplies, {
                    EveningPlanParts.optionsProp: ['Nothing else'],
                  }),
                ],
              ),
        );
      });
      await pump(tester);

      await say(tester, 'Tax return, an hour');
      await tester.pump();
      await tester.pump();

      expect(bubble('Tax return it is. Anything else?'), findsOneWidget);
      expect(find.byType(EveningPlanSoFar), findsOneWidget);
      // The agent showed the open card: the app asks nothing after it.
      expect(find.byType(EveningPlanFurtherCard), findsOneWidget);
      final reply = find.byKey(
        const ValueKey('front-quick-reply-Nothing else'),
      );
      await tester.ensureVisible(reply);
      await tester.pump();
      await tester.tap(reply);
      await tester.pump();
      await tester.pump();

      expect(said, ['Tax return, an hour', 'Nothing else']);
    });

    testWidgets('that cannot be read says so and keeps the words in the '
        'field', (tester) async {
      when(
        () => service.answer(
          plan: any(named: 'plan'),
          context: any(named: 'context'),
          text: any(named: 'text'),
        ),
      ).thenThrow(const FormatException('no tool call'));
      final messages = await pump(tester);

      await say(tester, 'Tax return');
      await tester.pump();

      expect(
        find.text(messages.dailyOsEveningPlanFailureNotUnderstood),
        findsOneWidget,
      );
      expect(find.text('Tax return'), findsOneWidget);
    });

    testWidgets('without a model points at the cards, which go on working', (
      tester,
    ) async {
      when(
        () => service.answer(
          plan: any(named: 'plan'),
          context: any(named: 'context'),
          text: any(named: 'text'),
        ),
      ).thenThrow(const EveningPlanUnavailableException());
      final messages = await pump(tester);

      await say(tester, 'Tax return');
      await tester.pump();
      expect(
        find.text(messages.dailyOsEveningPlanFailureNoModel),
        findsOneWidget,
      );

      await tester.tap(find.text(messages.dailyOsEveningPlanSkipToCards));
      await tester.pump();
      await tester.pump();
      expect(
        find.text(messages.dailyOsEveningPlanFailureNoModel),
        findsNothing,
      );
      expect(find.byType(EveningPlanLeftoversCard), findsOneWidget);
    });

    testWidgets('past the soft cap asks before another model call', (
      tester,
    ) async {
      opened = opened.copyWith(
        turns: [
          for (var i = 0; i < eveningPlanTurnSoftCap; i++)
            EveningPlanTurn(step: 'done', text: 'Answer $i', fromUser: true),
        ],
      );
      stubAnswer((plan) => EveningPlanTurnResult(plan: plan));
      final messages = await pump(tester);

      await say(tester, 'One more thing');
      await tester.pump();

      expect(find.text(messages.dailyOsEveningPlanCapReached), findsOneWidget);
      verifyNever(
        () => service.answer(
          plan: any(named: 'plan'),
          context: any(named: 'context'),
          text: any(named: 'text'),
        ),
      );

      await tester.tap(find.text(messages.dailyOsEveningPlanCapContinue));
      await tester.pump();
      expect(find.text(messages.dailyOsEveningPlanCapReached), findsNothing);
    });

    testWidgets('"stop for now" leaves the page, the draft kept', (
      tester,
    ) async {
      stubAnswer(
        (plan) => EveningPlanTurnResult(
          plan: plan.copyWith(openerDone: true),
          stop: true,
        ),
      );
      await pump(tester, page: const _Launcher());
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(EveningPlanPage), findsOneWidget);

      await say(tester, 'Stop for now');
      await tester.pumpAndSettle();

      expect(find.byType(EveningPlanPage), findsNothing);
      expect(saved.single.openerDone, isTrue);
      expect(confirmed, isEmpty);
      verify(() => prompts.onDraftLeft(saved.single)).called(1);
    });
  });

  group('a confirmed plan', () {
    setUp(() {
      opened = opened.copyWith(
        openerDone: true,
        furtherItemsDone: true,
        carryOvers: const [],
        confirmedAt: _confirmedAt,
        items: [
          _tax.copyWith(
            estimateMinutes: 60,
            startCue: 'After coffee',
            firstStep: 'Open the folder',
          ),
          _dentist.copyWith(estimateMinutes: 30),
        ],
      );
    });

    testWidgets('opens as the day view; checking an item off is a new '
        'confirmed revision', (tester) async {
      await pump(tester);

      expect(find.byType(EveningPlanDayView), findsOneWidget);
      expect(find.byType(AgentChatView), findsNothing);

      await tapKey(tester, 'evening_plan_outcome_tax_done');

      expect(confirmed.single.mustDo!.outcome, EveningPlanItemOutcome.done);
      expect(saved, isEmpty);
    });

    testWidgets('changes through the confirm card and saves again', (
      tester,
    ) async {
      final messages = await pump(tester);

      await tester.tap(find.text(messages.dailyOsEveningPlanChangePlan));
      await tester.pump();
      expect(find.byType(EveningPlanConfirmCard), findsOneWidget);
      expect(find.byType(EveningPlanDayView), findsNothing);

      await tapKey(tester, 'evening_plan_confirm_remove_dentist');
      await tapKey(tester, 'evening_plan_save');

      expect(confirmed.last.items.map((item) => item.id), ['tax']);
      expect(find.byType(EveningPlanDayView), findsOneWidget);
    });

    testWidgets('an item made from a task or a goal opens its source', (
      tester,
    ) async {
      opened = opened.copyWith(
        items: [...opened.items, _run.copyWith(estimateMinutes: 30)],
      );
      final routes = <String>[];
      nav_service.beamToNamedOverride = routes.add;
      await pump(tester);

      await tester.tap(find.text('Tax return'));
      await tester.tap(find.text('Run'));

      expect(routes, ['/tasks/task-1', goalDetailPath('run')]);
    });

    testWidgets('offers the evening routine once, while it is off', (
      tester,
    ) async {
      final messages = await pump(tester);

      await tester.ensureVisible(
        find.text(messages.dailyOsEveningPlanRemindOfferAction),
      );
      await tester.tap(find.text(messages.dailyOsEveningPlanRemindOfferAction));
      await tester.pump();
      await tester.pump();

      verify(() => prompts.setUp()).called(1);
      expect(stored[dailyOsEveningPlanEnabledSettingsKey], 'true');
      expect(find.byType(EveningPlanRemindOffer), findsNothing);
    });

    testWidgets('makes no such offer once the routine is on', (tester) async {
      stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
      await pump(tester);

      expect(find.byType(EveningPlanDayView), findsOneWidget);
      expect(find.byType(EveningPlanRemindOffer), findsNothing);
    });
  });

  group('loading', () {
    testWidgets('shows a spinner only until the session is open', (
      tester,
    ) async {
      final session = Completer<EveningPlanSession>();
      when(() => service.open(any())).thenAnswer((_) => session.future);
      await pump(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(AgentChatView), findsNothing);

      session.complete((plan: opened, context: planContext));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(AgentChatView), findsOneWidget);
    });

    testWidgets('a session that cannot open says so instead', (tester) async {
      when(() => service.open(any())).thenThrow(StateError('no database'));
      final messages = await pump(tester);

      expect(find.text(messages.dailyOsNextGenericError), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}

class _Page extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => EveningPlanPage(planDate: _day);
}

/// Opens the page on top of another route, so leaving it can be seen.
class _Launcher extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EveningPlanPage(planDate: _day),
        ),
      ),
      child: const Text('open'),
    ),
  );
}
