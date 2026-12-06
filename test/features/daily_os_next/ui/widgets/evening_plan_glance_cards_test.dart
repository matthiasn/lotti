import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_cards.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_glance_cards.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

final _day = DateTime(2024, 3, 16);

void main() {
  Future<AppLocalizations> pump(WidgetTester tester, Widget card) async {
    await tester.pumpWidget(
      makeTestableWidget(Material(child: SizedBox(width: 400, child: card))),
    );
    await tester.pump();
    return tester.element(find.byType(Material).last).messages;
  }

  group('day shape', () {
    final workingDay = (
      start: DateTime(2024, 3, 16, 9),
      end: DateTime(2024, 3, 16, 17),
    );

    testWidgets('draws each appointment as its span of the working day and '
        'names it under the bar', (tester) async {
      final messages = await pump(
        tester,
        EveningPlanDayShape(
          day: 'Saturday',
          appointments: [
            (
              title: 'Team sync',
              start: DateTime(2024, 3, 16, 10),
              end: DateTime(2024, 3, 16, 11),
            ),
            // Wholly outside the working day: named, not drawn.
            (
              title: 'Late dinner',
              start: DateTime(2024, 3, 16, 19),
              end: DateTime(2024, 3, 16, 21),
            ),
          ],
          workingDay: workingDay,
          freeMinutes: 420,
        ),
      );

      expect(find.text('Saturday'), findsOneWidget);
      expect(
        find.text(messages.dailyOsEveningPlanSpaceFree('7h')),
        findsOneWidget,
      );
      expect(find.text('Team sync'), findsOneWidget);
      expect(find.text('Late dinner'), findsOneWidget);
      // The track, then one span: 10–11 is an eighth of 9–17, one hour in.
      final spans = tester
          .widgetList<Positioned>(find.byType(Positioned))
          .where((span) => span.width != null)
          .toList();
      expect(spans, hasLength(1));
      final bar = tester.getSize(find.byType(Stack).last).width;
      expect(spans.single.left, closeTo(bar / 8, 0.01));
      expect(spans.single.width, closeTo(bar / 8, 0.01));
    });

    testWidgets('a day without appointments or known hours says so and draws '
        'no bar', (tester) async {
      final messages = await pump(
        tester,
        const EveningPlanDayShape(
          day: 'Saturday',
          appointments: [],
          workingDay: null,
          freeMinutes: null,
        ),
      );

      expect(
        find.text(messages.dailyOsEveningPlanSpaceNoAppointments('Saturday')),
        findsOneWidget,
      );
      expect(find.byType(Stack), findsNothing);
    });
  });

  testWidgets('the plan so far: the must-do first, estimates, and the '
      'budget', (tester) async {
    final messages = await pump(
      tester,
      EveningPlanSoFar(
        day: 'Saturday',
        plan: EveningPlanData(
          planDate: _day,
          freeMinutes: 240,
          items: const [
            EveningPlanItem(
              id: 'tax',
              title: 'Tax return',
              estimateMinutes: 60,
            ),
            EveningPlanItem(id: 'call', title: 'Call the dentist'),
          ],
        ),
      ),
    );

    expect(
      find.text(messages.dailyOsEveningPlanPageTitle('Saturday')),
      findsOneWidget,
    );
    expect(find.text(messages.dailyOsEveningPlanMustDoLabel), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Tax return')).dy,
      lessThan(tester.getTopLeft(find.text('Call the dentist')).dy),
    );
    expect(find.text('1h'), findsOneWidget);
    expect(find.byType(EveningPlanBudgetMeter), findsOneWidget);
  });
}
