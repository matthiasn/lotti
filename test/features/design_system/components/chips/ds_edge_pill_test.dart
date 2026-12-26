import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/chips/ds_edge_pill.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  /// The painted pill inside its larger tap target.
  Rect painted(WidgetTester tester) => tester.getRect(
    find.descendant(
      of: find.byType(DsEdgePill),
      matching: find.byType(DecoratedBox),
    ),
  );

  testWidgets('draws slim inside a full tap target and answers all over it', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Center(
          child: DsEdgePill(onTap: () => taps++, child: const Text('Update')),
        ),
      ),
    );
    final target = tester.getRect(find.byType(DsEdgePill));
    expect(target.height, TapTargets.compact);
    expect(painted(tester).height, DsPill.height);
    expect(painted(tester).center, target.center);

    await tester.tapAt(target.topCenter + const Offset(0, 1));
    await tester.tapAt(target.bottomCenter - const Offset(0, 1));
    expect(taps, 2);
  });

  testWidgets("wears an agent card's edge unless it is told another card's", (
    tester,
  ) async {
    Future<BoxDecoration> decorationOf(DsEdgePill pill) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(Center(child: pill)),
      );
      return tester
              .widget<DecoratedBox>(
                find.descendant(
                  of: find.byType(DsEdgePill),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .decoration
          as BoxDecoration;
    }

    final agent = await decorationOf(const DsEdgePill(child: Text('Update')));
    expect(
      agent.border!.top.color,
      tester.element(find.byType(DsEdgePill)).designTokens.colors.aiCard.edge,
    );

    final own = await decorationOf(
      const DsEdgePill(
        fillColor: Colors.white,
        borderColor: Colors.black,
        child: Text('Add'),
      ),
    );
    expect(own.color, Colors.white);
    expect(own.border!.top.color, Colors.black);
  });

  testWidgets('larger text grows it instead of being cut', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const Center(child: DsEdgePill(child: Text('Update'))),
        mediaQueryData: const MediaQueryData(textScaler: TextScaler.linear(3)),
      ),
    );
    expect(
      painted(tester).height,
      greaterThanOrEqualTo(tester.getSize(find.text('Update')).height),
    );
  });

  testWidgets('its label replaces its text, with the tap', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Center(
          child: DsEdgePill(
            onTap: () => taps++,
            semanticsLabel: 'Listen, about 3 min',
            child: const Text('3 min'),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('3 min'), findsNothing);
    tester.semantics.tap(find.semantics.byLabel('Listen, about 3 min'));
    expect(taps, 1);
    semantics.dispose();
  });
}
