import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_summary.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_panel.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_utils/screenshot_harness.dart' show loadAppFonts;
import '../../../../widget_test_utils.dart';
import '../../../goals/helpers/goal_home_fixtures.dart';
import '../../../habits/test_utils.dart';

const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '5ED4B7');
final _day = DateTime(2026, 6, 8);

DraftPlan _plan({required int done, required int open}) => DraftPlan(
  dayDate: _day,
  blocks: const [],
  bands: const [],
  capacityMinutes: 480,
  scheduledMinutes: 0,
  agendaItems: [
    for (var i = 0; i < done + open; i++)
      AgendaItem(
        id: 'item-$i',
        title: 'Item $i',
        category: _category,
        linkedBlockIds: const [],
        state: i < done ? AgendaItemState.done : AgendaItemState.open,
      ),
  ],
);

final _session = TimeBlock(
  id: 's',
  title: 'Write',
  start: DateTime(2026, 6, 8, 9),
  end: DateTime(2026, 6, 8, 10, 35),
  type: TimeBlockType.manual,
  state: TimeBlockState.completed,
  category: _category,
);

Future<void> _pump(
  WidgetTester tester,
  DraftPlan draft, {
  bool tracked = true,
  Size size = const Size(1280, 900),
  bool goalNeedsUser = false,
  bool briefingOpen = false,
  double textScale = 1,
}) async {
  setTestSurfaceSize(tester, size);
  final now = DateTime(2026, 6, 8, 9);
  final settings = MockSettingsDb();
  when(
    () => settings.itemByKey(any<String>()),
  ).thenAnswer((_) async => null);
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      SingleChildScrollView(
        child: DayAgendaSummary(
          draft: draft,
          actualBlocks: [if (tracked) _session],
        ),
      ),
      overrides: [
        habitsNowProvider.overrideWithValue(() => now),
        settingsDbProvider.overrideWithValue(settings),
        dayBriefingControllerProvider.overrideWithBuild(
          (_, _) => (open: briefingOpen, writing: false, error: null),
        ),
        dayBriefingProvider.overrideWith((ref, day) async => null),
        dayFocusProvider.overrideWith((ref, day) async => null),
        dayBriefingTaskProvider.overrideWith((ref, id) async => null),
        dayGoalsProvider.overrideWith(
          (ref, day) async =>
              (open: const <DayGoal>[], achieved: const <DayGoal>[]),
        ),
        agentResolvedSetupProvider.overrideWith((ref, id) async => null),
        habitsControllerProvider.overrideWith(
          () => FakeHabitsController(HabitsState.initial()),
        ),
        dayDueTasksProvider.overrideWith(
          (ref, date) async => (notDone: const <Task>[], done: const <Task>[]),
        ),
        goalHomeEntriesProvider.overrideWithValue((
          resolved: true,
          entries: [
            if (goalNeedsUser)
              goalTestHomeEntry(
                goalTestIdentity('swim', 'Swim'),
                goalTestOpenRow('Swim', today: GoalWindow.dayUtc(now)),
              ),
          ],
        )),
      ],
      mediaQueryData: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  setUpAll(loadAppFonts);

  final line = find.byKey(const Key('daily_os_agenda_summary_line'));
  String words(WidgetTester tester) =>
      tester.widget<Text>(line).textSpan!.toPlainText();
  double bar(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
      .value!;

  testWidgets("says what is done and the time spent, and under What's left "
      'what is left; the bar stays on what is done', (tester) async {
    await _pump(tester, _plan(done: 3, open: 2));
    final messages = tester.element(find.byType(DayAgendaSummary)).messages;
    expect(words(tester), '3 of 5 done · 1h 35m spent');
    expect(bar(tester), 0.6);

    await tester.tap(find.text(messages.dailyOsNextAgendaShowLeft).first);
    await tester.pump();
    expect(words(tester), '2 of 5 left · 1h 35m spent');
    expect(bar(tester), 0.6);

    await tester.tap(find.text(messages.dailyOsNextAgendaShowAll).first);
    await tester.pump();
    expect(words(tester), '3 of 5 done · 1h 35m spent');
  });

  testWidgets('says the plan is done once nothing is left', (tester) async {
    await _pump(tester, _plan(done: 2, open: 0), tracked: false);
    final messages = tester.element(find.byType(DayAgendaSummary)).messages;
    await tester.tap(find.text(messages.dailyOsNextAgendaShowLeft).first);
    await tester.pump();
    expect(words(tester), messages.dailyOsNextAgendaPlanDone);
  });

  testWidgets('without a plan it says only the time, and without either only '
      'the switch is there', (tester) async {
    await _pump(tester, _plan(done: 0, open: 0));
    expect(words(tester), '1h 35m spent');
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await _pump(tester, _plan(done: 0, open: 0), tracked: false);
    expect(line, findsNothing);
    final messages = tester.element(find.byType(DayAgendaSummary)).messages;
    expect(find.text(messages.dailyOsNextAgendaShowAll), findsWidgets);
  });

  testWidgets('offers to go through today while a goal needs the user', (
    tester,
  ) async {
    final open = find.byKey(const ValueKey('goal-today-session-open'));
    await _pump(tester, _plan(done: 1, open: 1));
    expect(open, findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, _plan(done: 1, open: 1), goalNeedsUser: true);
    expect(
      find.descendant(of: find.byType(GoalTodaySessionButton), matching: open),
      findsOneWidget,
    );
  });

  testWidgets('one line on a wide window; on a phone the switch goes under', (
    tester,
  ) async {
    final toggle = find.byWidgetPredicate((w) => w is DsSegmentedToggle<bool>);
    await _pump(tester, _plan(done: 1, open: 1));
    final wide = tester.getSize(find.byType(DayAgendaSummary)).height;
    expect(tester.getTopLeft(toggle).dx, greaterThan(640));

    await _pump(tester, _plan(done: 1, open: 1), size: const Size(390, 844));
    expect(
      tester.getTopLeft(toggle).dy,
      greaterThan(tester.getBottomLeft(line).dy),
    );
    expect(
      tester.getSize(find.byType(DayAgendaSummary)).height,
      greaterThan(wide),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone the briefing button is beside the words, and under '
      'them at a large text size', (tester) async {
    const phone = Size(390, 844);
    final button = find.byType(DayBriefingButton);
    await _pump(tester, _plan(done: 1, open: 1), size: phone);
    expect(
      tester.getTopLeft(button).dx,
      greaterThan(tester.getTopRight(line).dx),
    );
    final beside = tester.getSize(line).width;

    await _pump(tester, _plan(done: 1, open: 1), size: phone, textScale: 2);
    expect(
      tester.getTopLeft(button).dy,
      greaterThan(tester.getBottomLeft(line).dy),
    );
    expect(tester.getSize(line).width, greaterThan(beside));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the briefing unfolds in the card, under the controls, and its '
      'button is there on a day with nothing planned too', (tester) async {
    await _pump(tester, _plan(done: 0, open: 0), tracked: false);
    expect(find.byType(DayBriefingButton), findsOneWidget);
    expect(find.byType(DayBriefingPanel), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, _plan(done: 1, open: 1), briefingOpen: true);
    final card = tester.getRect(find.byType(DesignSystemSectionCard));
    final panel = tester.getRect(find.byType(DayBriefingPanel));
    // Its rows reach the card's edges.
    expect((panel.left, panel.right), (card.left, card.right));
    expect(panel.bottom, lessThanOrEqualTo(card.bottom));
    expect(
      panel.top,
      greaterThan(tester.getRect(find.byType(DayBriefingButton)).bottom),
    );
  });
}
