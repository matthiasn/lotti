import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/cards/ds_edge_action_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_helper.dart';
import '../../../../test_utils/screenshot_harness.dart';

void main() {
  const pill = Key('pill');

  setUpAll(loadAppFonts);

  Future<List<String>> pump(
    WidgetTester tester, {
    Widget? child,
    double textScale = 1,
    bool childClearsPill = false,
  }) async {
    final taps = <String>[];
    await tester.pumpWidget(
      WidgetTestBench(
        mediaQueryData: MediaQueryData(
          size: const Size(390, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 390,
            child: DsEdgeActionCard(
              actionKey: pill,
              label: 'Add pebble',
              onTap: () => taps.add('add'),
              childClearsPill: childClearsPill,
              child: child,
            ),
          ),
        ),
      ),
    );
    return taps;
  }

  testWidgets('the pill is centred on the top border and takes taps above it', (
    tester,
  ) async {
    final taps = await pump(tester, child: const Text('Pebbles'));

    final card = tester.getRect(find.byType(DesignSystemSectionCard));
    final button = tester.getRect(find.byKey(pill));
    expect(button.center.dy, card.top);
    expect(button.height, TapTargets.compact);

    await tester.tapAt(button.topCenter + const Offset(0, 2));
    await tester.tapAt(button.bottomCenter - const Offset(0, 2));
    expect(taps, ['add', 'add']);
  });

  testWidgets('without content the pill stands alone, in the same place', (
    tester,
  ) async {
    await pump(tester, child: const Text('Pebbles'));
    final withCard = tester.getRect(find.byKey(pill));

    final taps = await pump(tester);

    expect(find.byType(DesignSystemSectionCard), findsNothing);
    expect(tester.getRect(find.byKey(pill)), withCard);
    await tester.tap(find.byKey(pill));
    expect(taps, ['add']);
  });

  testWidgets('a child that keeps clear of the pill itself starts at the '
      "card's top edge; any other is held below it", (tester) async {
    double gap() =>
        tester.getRect(find.text('Pebbles')).top -
        tester.getRect(find.byType(DesignSystemSectionCard)).top;

    await pump(tester, child: const Text('Pebbles'));
    expect(gap(), greaterThan(0));

    await pump(tester, child: const Text('Pebbles'), childClearsPill: true);
    expect(gap(), 0);
  });

  testWidgets('large text moves the pill inside the card', (tester) async {
    await pump(tester, child: const Text('Pebbles'), textScale: 2);

    final card = tester.getRect(find.byType(DesignSystemSectionCard));
    expect(tester.getRect(find.byKey(pill)).top, greaterThan(card.top));
  });

  testWidgets('a card with a name ends a long one before its detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      WidgetTestBench(
        child: Center(
          child: SizedBox(
            width: 300,
            child: DsEdgeActionCard(
              actionKey: pill,
              label: 'Pebbles of every beach we ever walked together',
              detail: '2/4',
              semanticsLabel: 'Pebbles, 2 of 4',
              leading: const Text('o'),
              onTap: () {},
              child: const Text('Row'),
            ),
          ),
        ),
      ),
    );

    final name = tester.renderObject<RenderParagraph>(
      find.textContaining('Pebbles of'),
    );
    expect(name.didExceedMaxLines, isTrue);
    expect(tester.getSize(find.text('2/4')).height, name.size.height);
    expect(
      tester.getRect(find.byKey(pill)).right,
      lessThan(tester.getRect(find.byType(DesignSystemSectionCard)).right),
    );
    expect(find.byIcon(LottiIcons.add), findsNothing);
    expect(find.bySemanticsLabel('Pebbles, 2 of 4'), findsOneWidget);
  });
}
