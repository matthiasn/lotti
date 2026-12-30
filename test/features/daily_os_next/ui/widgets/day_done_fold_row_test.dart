import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_done_fold_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  makeTestableWidgetNoScroll(
    SingleChildScrollView(child: child),
    mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
  ),
);

void main() {
  group('DayDoneFoldRow', () {
    for (final expanded in [false, true]) {
      testWidgets('says how many are done and toggles '
          '(${expanded ? 'unfolded' : 'folded'})', (tester) async {
        final handle = tester.ensureSemantics();
        var toggles = 0;
        await _pump(
          tester,
          DayDoneFoldRow(
            count: 3,
            time: '9:00',
            expanded: expanded,
            onToggle: () => toggles++,
          ),
        );
        final messages = tester.element(find.byType(DayDoneFoldRow)).messages;

        expect(find.text(messages.dailyOsNextAgendaDoneRun(3)), findsOneWidget);
        expect(find.text('9:00'), findsOneWidget);
        expect(
          find.byIcon(
            expanded ? LottiIcons.chevronUp : LottiIcons.chevronDown,
          ),
          findsOneWidget,
        );
        expect(
          tester.getSemantics(find.byType(DayDoneFoldRow)),
          matchesSemantics(
            label: expanded
                ? messages.dailyOsNextAgendaHideDone
                : messages.dailyOsNextAgendaShowDone,
            isButton: true,
            hasExpandedState: true,
            isExpanded: expanded,
            hasTapAction: true,
          ),
        );

        await tester.tap(find.byType(DayDoneFoldRow));
        expect(toggles, 1);
        handle.dispose();
      });
    }
  });

  group('DayOpenDoneGroup', () {
    testWidgets('with nothing in it renders nothing', (tester) async {
      await _pump(
        tester,
        const DayOpenDoneGroup(label: 'Due', open: [], done: []),
      );

      expect(find.byType(DaySectionHeader), findsNothing);
    });

    testWidgets('with only what is left, the done rows and their fold are '
        'gone and the sum counts what is left', (tester) async {
      Widget group({List<Widget> open = const [Text('Open one')]}) =>
          DayOpenDoneGroup(
            label: 'Due',
            open: open,
            done: const [Text('Done one'), Text('Done two')],
            leftOnly: true,
          );
      await _pump(tester, group());
      final messages = tester.element(find.byType(DayOpenDoneGroup)).messages;

      expect(find.text(messages.dailyOsNextAgendaLeftOf(1, 3)), findsOneWidget);
      expect(find.text('Open one'), findsOneWidget);
      expect(find.byType(DayDoneFoldRow), findsNothing);

      // Nothing left: the whole group goes.
      await _pump(tester, group(open: const []));
      expect(find.byType(DaySectionHeader), findsNothing);
    });

    testWidgets('keeps its fold through a rebuild with new rows', (
      tester,
    ) async {
      Widget group(String doneTitle) => DayOpenDoneGroup(
        label: 'Due',
        open: const [Text('Open one')],
        done: [Text(doneTitle)],
      );
      await _pump(tester, group('Done one'));
      final messages = tester.element(find.byType(DayOpenDoneGroup)).messages;

      expect(find.text(messages.dailyOsNextAgendaDoneOf(1, 2)), findsOneWidget);
      await tester.tap(find.byType(DayDoneFoldRow));
      await tester.pump();
      expect(find.text('Done one'), findsOneWidget);

      // A reload hands in fresh rows; the group stays unfolded.
      await _pump(tester, group('Done again'));
      expect(find.text('Done again'), findsOneWidget);
    });
  });
}
