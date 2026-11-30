import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_card_band.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../test_utils/screenshot_harness.dart' show loadAppFonts;
import '../../../../../widget_test_utils.dart';

void main() {
  // These tests compare positions that depend on text width: pin the bundled
  // fonts so they read the same whichever suite ran first (test/README.md,
  // "Committed per-feature harnesses").
  setUpAll(loadAppFonts);
  Widget subject(Widget child, {double width = 1200}) => makeTestableWidget2(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: child),
    ),
    mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
  );

  group('ProjectCardBand', () {
    testWidgets('names itself, counts what is open and hosts its actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        subject(
          const ProjectCardBand(
            icon: LottiIcons.tip,
            title: 'Up next',
            count: 3,
            actions: SizedBox(key: ValueKey('actions'), width: 80, height: 20),
            child: Text('rows'),
          ),
        ),
      );

      expect(find.text('Up next'), findsOneWidget);
      expect(find.text('3 pending'), findsOneWidget);
      expect(find.byIcon(LottiIcons.tip), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('actions'))).dx,
        greaterThan(tester.getTopRight(find.text('3 pending')).dx),
      );
      expect(
        tester.getTopLeft(find.text('rows')).dy,
        greaterThan(tester.getBottomLeft(find.text('Up next')).dy),
      );
    });

    testWidgets('a header with actions is no taller than one without', (
      tester,
    ) async {
      Future<double> headingToRows({required bool withActions}) async {
        await tester.pumpWidget(
          subject(
            ProjectCardBand(
              icon: LottiIcons.tip,
              title: 'Up next',
              count: 1,
              actions: withActions
                  ? const SizedBox(width: 80, height: 40)
                  : null,
              child: const SizedBox(key: ValueKey('rows'), height: 10),
            ),
          ),
        );
        return tester.getTopLeft(find.byKey(const ValueKey('rows'))).dy -
            tester.getTopLeft(find.byType(ProjectCardBand)).dy;
      }

      expect(
        await headingToRows(withActions: true),
        await headingToRows(withActions: false),
      );
    });

    testWidgets('with nothing open it shows no count', (tester) async {
      await tester.pumpWidget(
        subject(
          const ProjectCardBand(
            icon: LottiIcons.tip,
            title: 'Up next',
            count: 0,
            child: Text('rows'),
          ),
        ),
      );

      expect(find.textContaining('pending'), findsNothing);
    });

    testWidgets('its hairline spans the band while its content keeps the '
        'agent report measure', (tester) async {
      await tester.pumpWidget(
        subject(
          const ProjectCardBand(
            icon: LottiIcons.tip,
            title: 'Up next',
            count: 1,
            child: SizedBox(key: ValueKey('content'), height: 10),
          ),
        ),
      );

      final band = tester.getRect(find.byType(ProjectCardBand));
      expect(band.width, 1200);
      expect(
        tester.getSize(find.byKey(const ValueKey('content'))).width,
        TldrBody.maxReadingWidth,
      );
    });
  });

  group('ProjectCardRowList', () {
    testWidgets('draws one hairline between each pair of rows', (
      tester,
    ) async {
      await tester.pumpWidget(
        subject(
          const ProjectCardRowList(
            children: [Text('one'), Text('two'), Text('three')],
          ),
          width: 400,
        ),
      );

      expect(find.byType(DesignSystemDivider), findsNWidgets(2));
      final first = tester.getRect(find.byType(DesignSystemDivider).first);
      expect(
        first.top,
        greaterThanOrEqualTo(tester.getRect(find.text('one')).bottom),
      );
      expect(
        first.bottom,
        lessThanOrEqualTo(tester.getRect(find.text('two')).top),
      );
    });

    testWidgets('its frame is drawn over the rows, not hidden behind them', (
      tester,
    ) async {
      await tester.pumpWidget(
        subject(const ProjectCardRowList(children: [Text('one')]), width: 400),
      );

      final frame = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(ProjectCardRowList),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(frame.position, DecorationPosition.foreground);
    });

    testWidgets('a single row has no hairline', (tester) async {
      await tester.pumpWidget(
        subject(const ProjectCardRowList(children: [Text('one')]), width: 400),
      );

      expect(find.byType(DesignSystemDivider), findsNothing);
    });
  });
}
