import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_providers.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_settings_section.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/utils/daily_os_preferences_keys.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockSettingsDb settingsDb;
  late MockGoalFollowService follows;
  late MockEveningPlanPrompts prompts;
  late Map<String, String?> stored;

  setUp(() {
    settingsDb = MockSettingsDb();
    follows = MockGoalFollowService();
    prompts = MockEveningPlanPrompts();
    stored = {};
    when(() => settingsDb.itemsByKeys(any())).thenAnswer((_) async => stored);
    when(() => settingsDb.saveSettingsItem(any(), any())).thenAnswer((
      invocation,
    ) async {
      stored[invocation.positionalArguments.first as String] =
          invocation.positionalArguments.last as String;
      return 1;
    });
    when(() => follows.followedGoal(any())).thenAnswer((_) async => null);
    when(
      () => follows.follow(
        followerAgentId: any(named: 'followerAgentId'),
        followedAgentId: any(named: 'followedAgentId'),
      ),
    ).thenAnswer((_) async {});
    when(() => prompts.setUp()).thenAnswer((_) async {});
  });

  tearDown(() => nav_service.beamToNamedOverride = null);

  Future<AppLocalizations> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      makeTestableWidget(
        const Material(child: EveningPlanSettingsSection()),
        overrides: [
          settingsDbProvider.overrideWithValue(settingsDb),
          goalFollowServiceProvider.overrideWithValue(follows),
          eveningPlanPromptsProvider.overrideWithValue(prompts),
          activeGoalAgentsProvider.overrideWith(
            (ref) async => [
              makeTestIdentity(
                id: 'journal',
                agentId: 'journal',
                displayName: 'Daily audio journal',
              ),
              makeTestIdentity(
                id: eveningPlanningGoalAgentId,
                agentId: eveningPlanningGoalAgentId,
                displayName: 'Tomorrow is planned',
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    return tester.element(find.byType(EveningPlanSettingsSection)).messages;
  }

  testWidgets('starts a session for tomorrow by hand, whatever the settings', (
    tester,
  ) async {
    final routes = <String>[];
    nav_service.beamToNamedOverride = routes.add;
    final messages = await withClock(
      Clock.fixed(DateTime(2024, 3, 15, 18)),
      () async {
        final messages = await pump(tester);
        await tester.tap(find.text(messages.dailyOsEveningPlanStartNow));
        return messages;
      },
    );

    expect(routes, ['/calendar/plan/2024-03-16']);
    // Off by default: no time and no goal to choose yet.
    expect(
      tester.widget<DesignSystemToggle>(find.byType(DesignSystemToggle)).value,
      isFalse,
    );
    expect(
      find.byKey(const Key('evening_plan_settings_reminder')),
      findsNothing,
    );
    expect(find.text(messages.dailyOsEveningPlanSettingsFollow), findsNothing);
  });

  testWidgets('the whole row is the switch, and off again by the same tap', (
    tester,
  ) async {
    final messages = await pump(tester);
    final row = find.text(messages.dailyOsEveningPlanSettingsEnable);

    await tester.tap(row);
    await tester.pump();
    await tester.pump();
    expect(stored[dailyOsEveningPlanEnabledSettingsKey], 'true');
    expect(
      tester.widget<DesignSystemToggle>(find.byType(DesignSystemToggle)).value,
      isTrue,
    );

    await tester.tap(row);
    await tester.pump();
    await tester.pump();
    expect(stored[dailyOsEveningPlanEnabledSettingsKey], 'false');
  });

  testWidgets('turning it on sets up the planning goal and opens the time '
      'and the goal to follow', (tester) async {
    final messages = await pump(tester);

    await tester.tap(find.byType(DesignSystemToggle));
    await tester.pump();
    await tester.pump();

    verify(() => prompts.setUp()).called(1);
    expect(stored[dailyOsEveningPlanEnabledSettingsKey], 'true');
    expect(
      tester
          .widget<DsSegmentedToggle<int>>(
            find.byKey(const Key('evening_plan_settings_reminder')),
          )
          .selected,
      eveningPlanDefaultReminderMinutes,
    );
    expect(
      find.text(messages.dailyOsEveningPlanSettingsFollow),
      findsOneWidget,
    );
    // The planning goal cannot follow itself.
    expect(find.text('Daily audio journal'), findsOneWidget);
    expect(find.text('Tomorrow is planned'), findsNothing);
  });

  testWidgets('the reminder moves to the chosen time', (tester) async {
    stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
    await pump(tester);
    final nine = const TimeOfDay(hour: 21, minute: 0).format(
      tester.element(find.byType(EveningPlanSettingsSection)),
    );

    await tester.tap(find.text(nine).last);
    await tester.pump();

    expect(stored[dailyOsEveningPlanReminderMinutesSettingsKey], '1260');
    expect(
      tester
          .widget<DsSegmentedToggle<int>>(
            find.byKey(const Key('evening_plan_settings_reminder')),
          )
          .selected,
      1260,
    );
  });

  testWidgets('a goal is followed by a tap and let go by another', (
    tester,
  ) async {
    stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
    await pump(tester);

    await tester.tap(find.text('Daily audio journal'));
    await tester.pump();
    verify(
      () => follows.follow(
        followerAgentId: eveningPlanningGoalAgentId,
        followedAgentId: 'journal',
      ),
    ).called(1);
    expect(find.byIcon(LottiIcons.confirm), findsOneWidget);

    await tester.tap(find.text('Daily audio journal'));
    await tester.pump();
    verify(
      () => follows.follow(
        followerAgentId: eveningPlanningGoalAgentId,
        followedAgentId: null,
      ),
    ).called(1);
    expect(find.byIcon(LottiIcons.confirm), findsNothing);
  });
}
