import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/plan_view_toggle.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

Widget _wrap(Widget child) => makeTestableWidget2(
  Scaffold(body: Center(child: child)),
  // A wide window, where it shares the date's row.
  mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
);

/// Each segment stacks an invisible bold ghost (reserving the
/// selected-state width) under the visible label, so a plain
/// `find.text` matches two Texts — the visible one is the Stack's
/// last child.
Finder _visibleLabel(String label) => find.text(label).last;

void main() {
  group('PlanViewToggle', () {
    testWidgets('renders Agenda, Day, Activity and Map labels', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlanViewToggle(
            selected: PlanView.agenda,
            onChanged: (_) {},
          ),
        ),
      );

      final messages = tester.element(find.byType(PlanViewToggle)).messages;
      expect(_visibleLabel(messages.dailyOsNextPlanViewAgenda), findsOneWidget);
      expect(_visibleLabel(messages.dailyOsNextPlanViewDay), findsOneWidget);
      expect(
        _visibleLabel(messages.dailyOsNextPlanViewActivity),
        findsOneWidget,
      );
      expect(_visibleLabel(messages.dailyOsNextPlanViewMap), findsOneWidget);
    });

    testWidgets('a narrow pane shows glyphs that name their view: the '
        'timeline glyph is the Day timeline, not Activity', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 320,
            child: PlanViewToggle(
              selected: PlanView.agenda,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      final toggle = tester.widget<DsSegmentedToggle<PlanView>>(
        find.byType(DsSegmentedToggle<PlanView>),
      );
      final icons = {
        for (final segment in toggle.segments) segment.value: segment.icon,
      };
      expect(icons, {
        PlanView.agenda: LottiIcons.list,
        PlanView.day: LottiIcons.timeline,
        PlanView.activity: LottiIcons.viewRows,
        PlanView.map: LottiIcons.map,
      });
      for (final segment in toggle.segments) {
        expect(segment.activeIcon, segment.icon, reason: '${segment.value}');
      }
    });

    testWidgets('words a little too wide for a narrow pane get smaller', (
      tester,
    ) async {
      // The longest words, as large as they are shown as words: in any font they need
      // more than the least room there is for words.
      Future<void> pump(double width) => tester.pumpWidget(
        makeTestableWidget2(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: Center(
                  child: PlanViewToggle(
                    selected: PlanView.map,
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
          locale: const Locale('fr'),
          mediaQueryData: const MediaQueryData(
            size: Size(1280, 800),
            textScaler: TextScaler.linear(1.3),
          ),
        ),
      );
      final toggle = find.byType(DsSegmentedToggle<PlanView>);
      await pump(800);
      final natural = tester.getSize(toggle).width;
      expect(tester.getRect(toggle).width, natural);

      await pump(natural - 10);
      expect(tester.getSize(toggle).width, natural);
      expect(tester.getRect(toggle).width, closeTo(natural - 10, 0.01));
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('on a phone the four words fill the row in equal parts, at '
        'double text size too', (tester) async {
      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(
          makeTestableWidget2(
            Scaffold(
              body: PlanViewToggle(
                selected: PlanView.agenda,
                onChanged: (_) {},
              ),
            ),
            mediaQueryData: MediaQueryData(
              size: const Size(390, 844),
              textScaler: TextScaler.linear(scale),
            ),
          ),
        );
        final toggle = tester.widget<DsSegmentedToggle<PlanView>>(
          find.byType(DsSegmentedToggle<PlanView>),
        );
        expect(toggle.expand, isTrue);
        expect(toggle.segments.map((s) => s.icon), everyElement(isNull));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('width is selection-invariant (header placement relies '
        'on it)', (tester) async {
      // The day header measures the toggle to decide inline-vs-stacked
      // placement; if selecting a segment changed the width (bold label),
      // the control would jump rows when tapped at borderline widths.
      await tester.pumpWidget(
        _wrap(PlanViewToggle(selected: PlanView.agenda, onChanged: (_) {})),
      );
      final agendaSelectedWidth = tester
          .getSize(find.byType(PlanViewToggle))
          .width;
      await tester.pumpWidget(
        _wrap(PlanViewToggle(selected: PlanView.day, onChanged: (_) {})),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final daySelectedWidth = tester
          .getSize(find.byType(PlanViewToggle))
          .width;
      expect(daySelectedWidth, agendaSelectedWidth);
    });

    testWidgets('selected Agenda chip uses teal fg + bold weight', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          PlanViewToggle(
            selected: PlanView.agenda,
            onChanged: (_) {},
          ),
        ),
      );

      final ctx = tester.element(find.byType(PlanViewToggle));
      final tokens = ctx.designTokens;
      final teal = tokens.colors.interactive.enabled;
      final agendaText = tester.widget<Text>(
        _visibleLabel(ctx.messages.dailyOsNextPlanViewAgenda),
      );
      final dayText = tester.widget<Text>(
        _visibleLabel(ctx.messages.dailyOsNextPlanViewDay),
      );

      expect(agendaText.style?.color, teal);
      expect(agendaText.style?.fontWeight, FontWeight.w600);
      expect(dayText.style?.color, isNot(teal));
      expect(dayText.style?.fontWeight, FontWeight.w500);
    });

    testWidgets('selected Day chip swaps the highlight to the Day side', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          PlanViewToggle(
            selected: PlanView.day,
            onChanged: (_) {},
          ),
        ),
      );

      final ctx = tester.element(find.byType(PlanViewToggle));
      final tokens = ctx.designTokens;
      final teal = tokens.colors.interactive.enabled;
      final agendaText = tester.widget<Text>(
        _visibleLabel(ctx.messages.dailyOsNextPlanViewAgenda),
      );
      final dayText = tester.widget<Text>(
        _visibleLabel(ctx.messages.dailyOsNextPlanViewDay),
      );

      expect(dayText.style?.color, teal);
      expect(dayText.style?.fontWeight, FontWeight.w600);
      expect(agendaText.style?.color, isNot(teal));
      expect(agendaText.style?.fontWeight, FontWeight.w500);
    });

    testWidgets('tapping Day chip fires onChanged(PlanView.day)', (
      tester,
    ) async {
      PlanView? received;
      await tester.pumpWidget(
        _wrap(
          PlanViewToggle(
            selected: PlanView.agenda,
            onChanged: (v) => received = v,
          ),
        ),
      );

      final messages = tester.element(find.byType(PlanViewToggle)).messages;
      await tester.tap(_visibleLabel(messages.dailyOsNextPlanViewDay));
      await tester.pump();

      expect(received, PlanView.day);
    });

    testWidgets('tapping Agenda chip fires onChanged(PlanView.agenda)', (
      tester,
    ) async {
      PlanView? received;
      await tester.pumpWidget(
        _wrap(
          PlanViewToggle(
            selected: PlanView.day,
            onChanged: (v) => received = v,
          ),
        ),
      );

      final messages = tester.element(find.byType(PlanViewToggle)).messages;
      await tester.tap(_visibleLabel(messages.dailyOsNextPlanViewAgenda));
      await tester.pump();

      expect(received, PlanView.agenda);
    });

    testWidgets('tapping Activity fires onChanged(PlanView.activity)', (
      tester,
    ) async {
      PlanView? received;
      await tester.pumpWidget(
        _wrap(
          PlanViewToggle(
            selected: PlanView.day,
            onChanged: (value) => received = value,
          ),
        ),
      );

      final messages = tester.element(find.byType(PlanViewToggle)).messages;
      await tester.tap(_visibleLabel(messages.dailyOsNextPlanViewActivity));
      await tester.pump();

      expect(received, PlanView.activity);
    });

    testWidgets(
      'tapping the already-selected chip still fires onChanged',
      (tester) async {
        var count = 0;
        await tester.pumpWidget(
          _wrap(
            PlanViewToggle(
              selected: PlanView.agenda,
              onChanged: (_) => count++,
            ),
          ),
        );

        final messages = tester.element(find.byType(PlanViewToggle)).messages;
        await tester.tap(_visibleLabel(messages.dailyOsNextPlanViewAgenda));
        await tester.pump();

        expect(count, 1);
      },
    );
  });
}
