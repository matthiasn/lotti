import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_progress.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/screenshot_harness.dart' show loadAppFonts;
import '../../../../widget_test_utils.dart';

const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '5ED4B7');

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
  WidgetTester tester, {
  required int done,
  required int open,
  bool tracked = true,
  Size size = const Size(1280, 900),
  double textScale = 1,
}) async {
  setTestSurfaceSize(tester, size);
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      SingleChildScrollView(
        child: DayAgendaProgress(
          items: [
            for (var i = 0; i < done + open; i++)
              AgendaItem(
                id: 'item-$i',
                title: 'Item $i',
                category: _category,
                linkedBlockIds: const [],
                state: i < done ? AgendaItemState.done : AgendaItemState.open,
              ),
          ],
          actualBlocks: [if (tracked) _session],
        ),
      ),
      mediaQueryData: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(loadAppFonts);

  final line = find.byKey(const Key('daily_os_agenda_summary_line'));
  final toggle = find.byType(DsSegmentedToggle<bool>);
  final bar = find.byType(DayProgressBar);
  String words(WidgetTester tester) =>
      tester.widget<Text>(line).textSpan!.toPlainText();

  testWidgets("says what is done and the time spent, and under What's left "
      'what is left; the line stays on what is done', (tester) async {
    await _pump(tester, done: 3, open: 2);
    final messages = tester.element(line).messages;
    for (final (side, says) in [
      (messages.dailyOsNextAgendaShowLeft, '2 of 5 left · 1h 35m spent'),
      (messages.dailyOsNextAgendaShowAll, '3 of 5 done · 1h 35m spent'),
    ]) {
      await tester.tap(find.text(side).first);
      await tester.pump();
      expect(words(tester), says);
      expect(tester.widget<DayProgressBar>(bar).value, 0.6);
    }
  });

  testWidgets('says the plan is done once nothing is left', (tester) async {
    await _pump(tester, done: 2, open: 0, tracked: false);
    final messages = tester.element(line).messages;
    await tester.tap(find.text(messages.dailyOsNextAgendaShowLeft).first);
    await tester.pump();
    expect(words(tester), messages.dailyOsNextAgendaPlanDone);
  });

  testWidgets('without a plan it says only the time, and without either only '
      'the switch is there', (tester) async {
    await _pump(tester, done: 0, open: 0);
    expect(words(tester), '1h 35m spent');
    expect(bar, findsNothing);

    await _pump(tester, done: 0, open: 0, tracked: false);
    expect(line, findsNothing);
    expect(toggle, findsOneWidget);
  });

  testWidgets('on a phone the switch shares the line of the words; at a large '
      'text size it goes under them and their line, which stay together', (
    tester,
  ) async {
    const phone = Size(390, 844);
    await _pump(tester, done: 1, open: 1, size: phone);
    expect(
      tester.getCenter(toggle).dy,
      closeTo(tester.getCenter(line).dy, 1),
    );
    expect(
      tester.getTopLeft(bar).dy,
      greaterThan(tester.getBottomLeft(toggle).dy),
    );

    await _pump(tester, done: 1, open: 1, size: phone, textScale: 2);
    expect(
      tester.getTopLeft(bar).dy,
      greaterThan(tester.getBottomLeft(line).dy),
    );
    expect(
      tester.getTopLeft(toggle).dy,
      greaterThan(tester.getBottomLeft(bar).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
