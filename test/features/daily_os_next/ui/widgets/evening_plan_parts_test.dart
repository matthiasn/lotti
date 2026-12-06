import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_controller.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_providers.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_cards.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_glance_cards.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_parts.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_summary_cards.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

final _day = DateTime(2024, 3, 16);

const _tax = EveningPlanItem(id: 'tax', title: 'Tax return');

EveningPlanTurn _shows(int index, List<Map<String, Object?>> parts) =>
    EveningPlanTurn(
      step: 'mustDo',
      text: 'Shown',
      fromUser: false,
      surface: composeEveningPlanSurface(eveningPlanSurfaceId(index), parts),
    );

Map<String, Object?> _part(
  String name, [
  Map<String, Object?> props = const {},
]) => eveningPlanPart(name, props);

void main() {
  setUpAll(registerAllFallbackValues);

  late MockEveningPlanService service;

  setUp(() {
    service = MockEveningPlanService();
    when(() => service.save(any())).thenAnswer((invocation) async {
      final plan = invocation.positionalArguments.single as EveningPlanData;
      return AgentDomainEntity.eveningPlan(
        id: eveningPlanEntityId(dayAgentIdForDate(_day)),
        agentId: dailyOsPlannerAgentId,
        dayId: dayAgentIdForDate(_day),
        data: plan,
        createdAt: _day,
        updatedAt: _day,
        vectorClock: null,
      ) as EveningPlanEntity;
    });
  });

  /// Opens a session on [plan] and draws part [part] of turn [turn] the way
  /// the page does. The session's own open card is asked after [plan]'s
  /// turns, so a test names turns by their index in [plan].
  Future<(AppLocalizations, EveningPlanController, ProviderContainer)> pump(
    WidgetTester tester,
    EveningPlanData plan,
    int turn,
    Map<String, Object?> part, {
    EveningPlanContext context = const EveningPlanContext(),
  }) async {
    when(
      () => service.open(any()),
    ).thenAnswer((_) async => (plan: plan, context: context));
    final container = ProviderContainer(
      overrides: [
        eveningPlanServiceProvider.overrideWithValue(service),
        eveningPlanPromptsProvider.overrideWithValue(MockEveningPlanPrompts()),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
      ],
    );
    addTearDown(container.dispose);
    final provider = eveningPlanControllerProvider(_day);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final controller = container.read(provider.notifier);
    await tester.pumpWidget(
      makeTestableWidget(
        Material(
          child: SingleChildScrollView(
            child: Consumer(
              builder: (context, ref, _) => EveningPlanPartBuilder(
                state: container.read(provider).requireValue,
                controller: controller,
                day: 'Saturday',
                onOpenSource: (_) {},
              ).build(context, turn, part),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return (
      tester.element(find.byType(Material).last).messages,
      controller,
      container,
    );
  }

  final chosen = EveningPlanData(
    planDate: _day,
    openerDone: true,
    freeMinutes: 240,
    items: [_tax.copyWith(estimateMinutes: 60)],
  );

  group('a step card', () {
    testWidgets('at its latest showing, answered, folds with the way back '
        'in', (tester) async {
      final plan = chosen.copyWith(
        turns: [
          _shows(0, [_part(EveningPlanParts.mustDo)]),
        ],
      );
      final messages = (await pump(
        tester,
        plan,
        0,
        _part(EveningPlanParts.mustDo),
      )).$1;

      expect(find.byType(EveningPlanMustDoCard), findsNothing);
      expect(
        find.byKey(const ValueKey('evening_plan_answered_mustDo')),
        findsOneWidget,
      );
      expect(find.text(messages.dailyOsEveningPlanChange), findsOneWidget);
    });

    testWidgets('at an earlier showing reads answered, changed further down', (
      tester,
    ) async {
      final plan = chosen.copyWith(
        turns: [
          _shows(0, [_part(EveningPlanParts.mustDo)]),
          _shows(1, [_part(EveningPlanParts.mustDo)]),
        ],
      );
      final messages = (await pump(
        tester,
        plan,
        0,
        _part(EveningPlanParts.mustDo),
      )).$1;

      expect(
        find.byKey(const ValueKey('evening_plan_answered_mustDo_earlier')),
        findsOneWidget,
      );
      expect(find.text(messages.dailyOsEveningPlanChange), findsNothing);
    });

    testWidgets('at an earlier showing, unanswered, shows nothing', (
      tester,
    ) async {
      final plan = EveningPlanData(
        planDate: _day,
        openerDone: true,
        turns: [
          _shows(0, [_part(EveningPlanParts.mustDo)]),
          _shows(1, [_part(EveningPlanParts.mustDo)]),
        ],
      );
      await pump(tester, plan, 0, _part(EveningPlanParts.mustDo));

      expect(find.byType(EveningPlanMustDoCard), findsNothing);
      expect(find.byType(EveningPlanAnsweredLine), findsNothing);
    });

    testWidgets('that needs a must-do shows nothing without one', (
      tester,
    ) async {
      final plan = EveningPlanData(planDate: _day, openerDone: true);
      for (final name in [
        EveningPlanParts.moreItems,
        EveningPlanParts.startCue,
        EveningPlanParts.review,
        EveningPlanParts.leftovers,
        EveningPlanParts.planSoFar,
        'Unknown',
      ]) {
        await pump(tester, plan, 0, _part(name));
        expect(find.byType(Card), findsNothing, reason: name);
        expect(find.byType(EveningPlanCard), findsNothing, reason: name);
      }
    });
  });

  group('an estimate', () {
    testWidgets('offers its chips until one is picked, then folds', (
      tester,
    ) async {
      final unsized = EveningPlanData(
        planDate: _day,
        openerDone: true,
        items: const [_tax],
        turns: [
          _shows(0, [
            _part(EveningPlanParts.estimate, {
              EveningPlanParts.itemProp: 'tax',
            }),
          ]),
        ],
      );
      final estimate = _part(EveningPlanParts.estimate, {
        EveningPlanParts.itemProp: 'tax',
      });
      await pump(tester, unsized, 0, estimate);
      expect(find.byType(EveningPlanEstimateCard), findsOneWidget);

      final messages = (await pump(
        tester,
        unsized.copyWith(items: [_tax.copyWith(estimateMinutes: 30)]),
        0,
        estimate,
      )).$1;
      expect(find.byType(EveningPlanEstimateCard), findsNothing);
      expect(
        find.textContaining(
          '${messages.dailyOsEveningPlanEstimateTitle} · Tax return · 30m',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('of no plan item shows nothing', (tester) async {
      await pump(
        tester,
        chosen,
        0,
        _part(EveningPlanParts.estimate, {EveningPlanParts.itemProp: 'gone'}),
      );

      expect(find.byType(EveningPlanEstimateCard), findsNothing);
      expect(find.byType(EveningPlanAnsweredLine), findsNothing);
    });
  });

  testWidgets('the opener offers the cards until it is answered', (
    tester,
  ) async {
    final fresh = EveningPlanData(planDate: _day).askOpenCard();
    final messages = (await pump(
      tester,
      fresh,
      0,
      _part(EveningPlanParts.opener),
    )).$1;
    expect(find.text(messages.dailyOsEveningPlanSkipToCards), findsOneWidget);

    await pump(
      tester,
      fresh.copyWith(openerDone: true),
      0,
      _part(EveningPlanParts.opener),
    );
    expect(find.text(messages.dailyOsEveningPlanSkipToCards), findsNothing);
  });

  testWidgets('the glance parts draw the plan as it stands', (tester) async {
    final context = EveningPlanContext(
      appointments: [
        (
          title: 'Team sync',
          start: DateTime(2024, 3, 16, 10),
          end: DateTime(2024, 3, 16, 11),
        ),
      ],
    );
    await pump(
      tester,
      chosen,
      0,
      _part(EveningPlanParts.dayShape),
      context: context,
    );
    expect(find.byType(EveningPlanDayShape), findsOneWidget);
    expect(find.text('Team sync'), findsOneWidget);

    await pump(tester, chosen, 0, _part(EveningPlanParts.budget));
    expect(find.byType(EveningPlanBudgetMeter), findsOneWidget);

    await pump(tester, chosen, 0, _part(EveningPlanParts.planSoFar));
    expect(find.byType(EveningPlanSoFar), findsOneWidget);

    await pump(
      tester,
      chosen.copyWith(
        turns: [
          _shows(0, [_part(EveningPlanParts.review)]),
        ],
      ),
      0,
      _part(EveningPlanParts.review),
    );
    expect(find.byType(EveningPlanConfirmCard), findsOneWidget);
  });

  group('words', () {
    testWidgets('the app asks each card in its own words', (tester) async {
      final ready = chosen.copyWith(
        furtherItemsDone: true,
        items: [
          _tax.copyWith(
            estimateMinutes: 60,
            startCue: 'After coffee',
            firstStep: 'Open the folder',
          ),
        ],
      );
      final (messages, controller, container) = await pump(
        tester,
        ready,
        0,
        _part('Unknown'),
      );
      final builder = EveningPlanPartBuilder(
        state: container.read(eveningPlanControllerProvider(_day)).requireValue,
        controller: controller,
        day: 'Saturday',
        onOpenSource: (_) {},
      );
      final context = tester.element(find.byType(Material).last);

      EveningPlanTurn asked(EveningPlanStep step, [String? item]) =>
          EveningPlanTurn(
            step: step.name,
            text: '',
            fromUser: false,
            fromApp: true,
            surface: item == null
                ? null
                : composeEveningPlanSurface('turn-0', [
                    _part(EveningPlanParts.estimate, {
                      EveningPlanParts.itemProp: item,
                    }),
                  ]),
          );

      expect(
        builder.words(context, asked(EveningPlanStep.opener)),
        messages.dailyOsEveningPlanOpener('Saturday'),
      );
      expect(
        builder.words(context, asked(EveningPlanStep.leftovers)),
        messages.dailyOsEveningPlanLeftoversQuestion,
      );
      expect(
        builder.words(context, asked(EveningPlanStep.mustDo)),
        messages.dailyOsEveningPlanMustDoQuestion,
      );
      expect(
        builder.words(context, asked(EveningPlanStep.furtherItems)),
        messages.dailyOsEveningPlanFurtherQuestion,
      );
      expect(
        builder.words(context, asked(EveningPlanStep.estimates, 'tax')),
        messages.dailyOsEveningPlanEstimateQuestion('Tax return'),
      );
      expect(builder.words(context, asked(EveningPlanStep.estimates)), '');
      expect(
        builder.words(context, asked(EveningPlanStep.startCue)),
        messages.dailyOsEveningPlanStartQuestion,
      );
      expect(
        builder.words(context, asked(EveningPlanStep.confirm)),
        [
          messages.dailyOsEveningPlanReadBackMustDo(
            'Tax return',
            'After coffee',
            'Open the folder',
          ),
          messages.dailyOsEveningPlanReadBackTotal('1h', '4h'),
        ].join(' '),
      );
      expect(builder.words(context, asked(EveningPlanStep.done)), '');
      // What the user or the agent said is shown as it was said.
      expect(
        builder.words(
          context,
          const EveningPlanTurn(
            step: 'mustDo',
            text: 'Noted.',
            fromUser: false,
          ),
        ),
        'Noted.',
      );
    });
  });
}
