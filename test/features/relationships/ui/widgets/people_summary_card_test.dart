import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/ui/model/people_list_model.dart';
import 'package:lotti/features/relationships/ui/widgets/people_summary_card.dart';
import 'package:lotti/themes/theme_text_styles.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  final at = DateTime(2026, 8);

  RelationshipListItem person(String title, {String? nickname}) => (
    relationship: RelationshipEntry(
      meta: Metadata(
        id: 'rel-$title',
        createdAt: at,
        updatedAt: at,
        dateFrom: at,
        dateTo: at,
      ),
      data: RelationshipData(
        title: title,
        nickname: nickname,
        important: true,
        status: RelationshipStatus.active(id: 's', createdAt: at, utcOffset: 0),
      ),
    ),
    lastMeeting: null,
    lastCheckIn: null,
  );

  PeopleSummary summary({
    int dueNow = 0,
    int enrolled = 4,
    int notEnrolled = 0,
    RelationshipListItem? nextDue,
    DateTime? nextDueAt,
    RelationshipListItem? mostOverdue,
  }) => (
    dueNow: dueNow,
    enrolled: enrolled,
    notEnrolled: notEnrolled,
    nextDue: nextDue,
    nextDueAt: nextDueAt,
    mostOverdue: mostOverdue,
  );

  group('each half is a door to its own subject', () {
    testWidgets('the count opens the person it is counting, and the right '
        'half the one it names', (tester) async {
      final overdue = person('Pip');
      final next = person('Tilly');
      final opened = <String>[];

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          PeopleSummaryCard(
            summary: summary(
              dueNow: 1,
              nextDue: next,
              nextDueAt: DateTime(2026, 8, 19),
              mostOverdue: overdue,
            ),
            onOpenNextDue: opened.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Both halves show the handle that says they are doors. Without it
      // the card was the largest, most saturated block on the tab and gave
      // the reader no reason to believe it did anything.
      expect(find.byIcon(LottiIcons.chevronRight), findsNWidgets(2));
      // Both doors start on one line, whatever their heights: a centred
      // door floated the shorter half's caption half a line below the
      // other's. The chevrons step down to the value line, under the
      // captions.
      final dueCaption = tester.getRect(find.text('Due now'));
      final nextCaption = tester.getRect(find.text('Next due'));
      expect(dueCaption.top, closeTo(nextCaption.top, 0.5));
      for (final chevron in find.byIcon(LottiIcons.chevronRight).evaluate()) {
        expect(
          tester.getRect(find.byWidget(chevron.widget)).top,
          greaterThan(dueCaption.top),
        );
      }

      await tester.tap(find.byKey(const ValueKey('people-summary-due-open')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('people-summary-next-due-open')),
      );
      await tester.pumpAndSettle();

      // The count is about the lapse; the sentence is about the next one.
      // Folding them into one destination would make the card say "next
      // due" while opening someone already overdue.
      expect(opened, [
        overdue.relationship.meta.id,
        next.relationship.meta.id,
      ]);
    });

    testWidgets('at large text the chevrons still sit on the value line, '
        'under the taller caption', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          PeopleSummaryCard(
            summary: summary(
              dueNow: 1,
              nextDue: person('Tilly'),
              nextDueAt: DateTime(2026, 8, 19),
              mostOverdue: person('Pip'),
            ),
            onOpenNextDue: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final caption = tester.getRect(find.text('Due now'));
      for (final chevron in find.byIcon(LottiIcons.chevronRight).evaluate()) {
        expect(
          tester.getRect(find.byWidget(chevron.widget)).top,
          greaterThanOrEqualTo(caption.bottom - 0.5),
          reason: 'a fixed step drifted into the scaled caption',
        );
      }
    });

    testWidgets('at large text the halves stack — the right one is never '
        'squeezed to a column a letter wide — and sit side by side at 1x', (
      tester,
    ) async {
      Future<void> pumpAt(double scale) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            PeopleSummaryCard(
              summary: summary(
                dueNow: 1,
                nextDue: person('Tilly'),
                nextDueAt: DateTime(2026, 8, 19),
                mostOverdue: person('Pip'),
              ),
              onOpenNextDue: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpAt(1.6);
      final due = tester.getRect(find.text('Due now'));
      final next = tester.getRect(find.text('Next due'));
      expect(next.top, greaterThan(due.bottom));
      expect(next.left, closeTo(due.left, 0.5));

      await pumpAt(1);
      expect(
        tester.getRect(find.text('Next due')).left,
        greaterThan(tester.getRect(find.text('Due now')).right),
      );
    });

    testWidgets('each live half is announced as a button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          PeopleSummaryCard(
            summary: summary(
              dueNow: 1,
              nextDue: person('Tilly'),
              nextDueAt: DateTime(2026, 8, 19),
              mostOverdue: person('Pip'),
            ),
            onOpenNextDue: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final key in [
        'people-summary-due-open',
        'people-summary-next-due-open',
      ]) {
        final node = tester.getSemantics(find.byKey(ValueKey(key)));
        expect(node.flagsCollection.isButton, isTrue, reason: key);
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      }
      handle.dispose();
    });

    testWidgets('a half with nobody behind it is inert and shows no handle', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          PeopleSummaryCard(summary: summary(), onOpenNextDue: (_) {}),
        ),
      );
      await tester.pumpAndSettle();

      // Nothing is due and nobody is next: no chevron may promise a tap
      // that goes nowhere.
      expect(
        find.byKey(const ValueKey('people-summary-due-open')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('people-summary-next-due-open')),
        findsNothing,
      );
      expect(find.byIcon(LottiIcons.chevronRight), findsNothing);
    });
  });

  Future<void> pump(WidgetTester tester, PeopleSummary summary) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(PeopleSummaryCard(summary: summary)),
    );
    await tester.pumpAndSettle();
  }

  Color numeralColor(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('people-summary-due-count')))
      .style!
      .color!;

  testWidgets('names the due count over the enrolled count, who is due next '
      'and on which day, and how many are not enrolled', (tester) async {
    await pump(
      tester,
      summary(
        dueNow: 1,
        notEnrolled: 1,
        nextDue: person('Bo'),
        nextDueAt: DateTime(2026, 7, 23),
      ),
    );

    expect(find.text('Due now'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('/ 4 with reminders'), findsOneWidget);
    // Caption, name, day — the day on a line of its own. Wrapped into one
    // run it was the day that ellipsed, and a date the reader cannot finish
    // is nothing, while a truncated name is still recognisable.
    // 2026-07-23 is a Thursday; the day carries no time — it is a deadline.
    expect(find.text('Next due'), findsOneWidget);
    expect(find.text('Bo'), findsOneWidget);
    expect(find.text('Thu 23 Jul'), findsOneWidget);
    final day = tester
        .widget<Text>(find.byKey(const ValueKey('people-summary-next-due-day')))
        .style;
    // The feature's date style: open digits in the UI face, not a
    // monospace face of its own.
    expect(day?.fontFeatures, dateFigureFontFeatures);
    expect(day?.fontFamily, isNot('Inconsolata'));
    expect(find.text('1 person without reminders'), findsOneWidget);
    // The card hugs its two facts: the divider runs the taller half's
    // height and no further. Its default length inside the intrinsic row
    // once made the card a quarter-screen of void above the list.
    final divider = tester.getRect(
      find.byKey(const ValueKey('people-summary-divider')),
    );
    final dueCaption = tester.getRect(find.text('Due now'));
    final nextCaption = tester.getRect(find.text('Next due'));
    final nextDay = tester.getRect(find.text('Thu 23 Jul'));
    expect(divider.height, lessThan(120), reason: 'hugs four text lines');
    expect(divider.top, lessThanOrEqualTo(dueCaption.top + 0.5));
    expect(divider.bottom, greaterThanOrEqualTo(nextDay.bottom - 0.5));
    expect(
      dueCaption.top,
      closeTo(nextCaption.top, 0.5),
      reason: 'the halves start on one line',
    );
    // A non-zero due count is the one thing on the card that may shout —
    // in the overdue pill's own warning ink, so amber has one form here.
    final tokens = tester.element(find.byType(PeopleSummaryCard)).designTokens;
    expect(numeralColor(tester), tokens.colors.alert.warning.ink);
  });

  testWidgets('a calm morning reads as a quiet zero — no warning ink, and '
      'no not-enrolled line when everyone is enrolled', (tester) async {
    await pump(
      tester,
      summary(nextDue: person('Mira'), nextDueAt: DateTime(2026, 8, 24)),
    );

    expect(find.text('0'), findsOneWidget);
    final tokens = tester.element(find.byType(PeopleSummaryCard)).designTokens;
    expect(numeralColor(tester), tokens.colors.text.highEmphasis);
    expect(find.textContaining('without reminders'), findsNothing);
    expect(find.text('Mira'), findsOneWidget);
    expect(find.text('Mon 24 Aug'), findsOneWidget);
  });

  testWidgets('names the next-due person by nickname when they have one — '
      'the way the user talks about them', (tester) async {
    await pump(
      tester,
      summary(
        nextDue: person('Captain Bo Glacier', nickname: 'Bo'),
        nextDueAt: DateTime(2026, 7, 23),
      ),
    );

    expect(find.text('Bo'), findsOneWidget);
    expect(find.text('Thu 23 Jul'), findsOneWidget);
    expect(find.textContaining('Captain'), findsNothing);
  });

  testWidgets('with nobody ahead on a cadence it says so instead of naming '
      'no one', (tester) async {
    await pump(tester, summary(enrolled: 2, notEnrolled: 3));

    expect(find.text('No one due'), findsOneWidget);
    expect(find.text('3 people without reminders'), findsOneWidget);
  });
}
