import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_covers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../test_utils.dart';

void main() {
  /// From October 2024 on, with the penguin year read and nothing before it.
  TunnelMonthBook book({bool fails = false}) => TunnelMonthBook(
    buildTunnelYears(
      [penguinTunnelSources()],
      lifeWeeks: fails ? tunnelWeekCount : 120,
      lifeYears: const [2026, 2025, 2024],
      firstEntry: fails ? null : DateTime(2024, 10, 5),
    ),
  );

  Future<List<Object>> pump(
    WidgetTester tester, {
    required bool isList,
    int year = 2026,
    DateTime? shown,
    bool fails = false,
  }) async {
    final asked = <Object>[];
    tester.view
      ..physicalSize = const Size(390, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: isList
              ? TunnelMonthList(
                  book: book(fails: fails),
                  year: year,
                  shown: shown,
                  onYear: asked.add,
                  onMonth: asked.add,
                )
              : TunnelMonthCovers(
                  book: book(fails: fails),
                  year: year,
                  onYear: asked.add,
                  onMonth: asked.add,
                ),
        ),
      ),
    );
    return asked;
  }

  const names = [
    'December', 'November', 'October', 'September', 'August', 'July', //
    'June', 'May', 'April', 'March', 'February', 'January',
  ];

  testWidgets('the covers go from the newest month to the oldest, two in a '
      'row, each with its number', (tester) async {
    final asked = await pump(tester, isList: false);
    final places = [for (final it in names) tester.getTopLeft(find.text(it))];
    for (var i = 0; i < names.length; i += 2) {
      expect(places[i].dy, places[i + 1].dy);
      expect(places[i].dx, lessThan(places[i + 1].dx));
      if (i > 0) expect(places[i].dy, greaterThan(places[i - 1].dy));
    }
    expect(find.text('4 memories'), findsWidgets);
    expect(find.text('Nothing kept yet'), findsOneWidget);
    await tester.tap(find.text('July'));
    expect(asked, [DateTime(2026, 7)]);
  });

  testWidgets('every year is one tap away', (tester) async {
    final asked = await pump(tester, isList: false);
    final chips = tester.widgetList<DesignSystemChip>(
      find.byType(DesignSystemChip),
    );
    expect(
      [for (final it in chips) (it.label, it.selected)],
      [('2026', true), ('2025', false), ('2024', false)],
    );
    await tester.tap(find.text('2024'));
    expect(asked, [2024]);
  });

  testWidgets('a month that is still to be read does not say it is empty', (
    tester,
  ) async {
    await pump(tester, isList: false, year: 2024);
    expect(find.text('October'), findsOneWidget);
    expect(find.text('September'), findsNothing);
    expect(find.text('Nothing kept yet'), findsNothing);
  });

  testWidgets('beside the page the shown month is marked, and the arrows go '
      'from year to year', (tester) async {
    final semantics = tester.ensureSemantics();
    var asked = await pump(tester, isList: true, shown: DateTime(2026, 11));
    expect(
      tester.getSemantics(find.text('November')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text('October')),
      isSemantics(isButton: true, isSelected: false),
    );
    await tester.tap(find.text('October'));
    await tester.tap(find.byTooltip('Go to 2025'));
    expect(asked, [DateTime(2026, 10), 2025]);
    // There is no year after this one.
    expect(find.byTooltip('Go to 2027'), findsNothing);

    asked = await pump(tester, isList: true, year: 2024);
    await tester.tap(find.byTooltip('Go to 2025'));
    expect(asked, [2025]);
    expect(find.byTooltip('Go to 2023'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a year that could not be read says so', (tester) async {
    for (final isList in [false, true]) {
      final error = find.textContaining('could not be read');
      await pump(tester, isList: isList, fails: true);
      expect(error, findsNothing);
      await pump(tester, isList: isList, fails: true, year: 2025);
      expect(error, findsOneWidget);
    }
  });
}
