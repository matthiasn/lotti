import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_summary.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_panel.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

Future<void> _pump(WidgetTester tester, {required bool open}) async {
  final settings = MockSettingsDb();
  when(
    () => settings.itemByKey(any<String>()),
  ).thenAnswer((_) async => null);
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      SingleChildScrollView(
        child: DayAgendaSummary(
          draft: DraftPlan.emptyForDay(DateTime(2026, 6, 8)),
        ),
      ),
      overrides: [
        settingsDbProvider.overrideWithValue(settings),
        dayBriefingControllerProvider.overrideWithBuild(
          (_, _) => (open: open, writing: false, error: null),
        ),
        dayBriefingProvider.overrideWith((ref, day) async => null),
        agentResolvedSetupProvider.overrideWith((ref, id) async => null),
      ],
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('the briefing is one button, on a day with nothing planned too, '
      'and unfolds in a card under it', (tester) async {
    await _pump(tester, open: false);
    expect(find.byType(DayBriefingButton), findsOneWidget);
    expect(find.byType(DayBriefingPanel), findsNothing);
    expect(find.byType(DsRowsCard), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, open: true);
    final card = tester.getRect(find.byType(DsRowsCard));
    final panel = tester.getRect(find.byType(DayBriefingPanel));
    expect(card.expandToInclude(panel), card);
    expect(
      card.top,
      greaterThanOrEqualTo(
        tester.getRect(find.byType(DayBriefingButton)).bottom,
      ),
    );
  });
}
