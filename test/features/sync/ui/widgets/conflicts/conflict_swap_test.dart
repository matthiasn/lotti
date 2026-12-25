import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_swap.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/title_diff.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../widget_test_utils.dart';

void main() {
  group('markDifferences', () {
    List<(String, bool)> marked(String text, String other) => markDifferences(
      text,
      computeTitleDiff(other, text).remote,
    );

    test('marks what the other text does not say', () {
      expect(marked('Launch the habitat now', 'Inspect the habitat'), [
        ('Launch ', true),
        ('the habitat ', false),
        ('now', true),
      ]);
    });

    test('keeps the line breaks and spaces of the text', () {
      const text = 'Manifest\n\n40 crates,  pallet 14\nmissing';
      final runs = marked(text, 'Manifest\n38 crates, missing');

      expect(runs.map((run) => run.$1).join(), text);
      expect(
        [
          for (final (run, differs) in runs)
            if (differs) run.trim(),
        ],
        ['40', 'pallet 14'],
      );
    });
  });

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    makeTestableWidgetNoScroll(Scaffold(body: Center(child: child))),
  );

  testWidgets('a block takes its value on a tap, wherever it is hit, and '
      'reads as one button', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pump(
      tester,
      ConflictSwapBlock(
        source: 'The Mac, 10:19',
        semanticsLabel: 'Use text A from The Mac',
        note: 'Formatting differs',
        onTap: () => taps++,
        child: const Text('A'),
      ),
    );

    expect(
      tester.getSemantics(find.byType(ConflictSwapBlock)),
      matchesSemantics(
        label: 'Use text A from The Mac. Formatting differs',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tapAt(
      tester.getBottomRight(find.byType(ConflictSwapBlock)) -
          const Offset(12, 4),
    );
    expect(taps, 1);
    expect(find.text('The Mac, 10:19'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a pill is a full target around a smaller shape', (tester) async {
    var taps = 0;
    await pump(
      tester,
      ConflictSwapPill(
        label: 'High',
        semanticsLabel: 'Use priority High from The Mac',
        onTap: () => taps++,
      ),
    );

    final box = tester.getRect(find.byType(ConflictSwapPill));
    expect(box.height, 48);
    await tester.tapAt(box.topCenter + const Offset(0, 2));
    expect(taps, 1);
    expect(find.byIcon(LottiIcons.compare), findsOneWidget);
  });

  testWidgets('to read only, neither offers a swap', (tester) async {
    await pump(
      tester,
      const Column(
        children: [
          ConflictSwapPill(label: 'High', semanticsLabel: 'High', onTap: null),
          ConflictSwapBlock(
            source: 'The Mac',
            semanticsLabel: 'A',
            onTap: null,
            child: Text('A'),
          ),
        ],
      ),
    );

    expect(find.text('High'), findsOneWidget);
    expect(find.byIcon(LottiIcons.compare), findsNothing);
  });

  testWidgets('what differs is heavier than what both share', (tester) async {
    await pump(
      tester,
      const ConflictOtherText([('40 ', true), ('crates', false)]),
    );

    final root = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
    final [differs, shared] = root.children!.cast<TextSpan>();
    expect(differs.style!.fontWeight, FontWeight.w600);
    expect(shared.style, isNull);
    expect(root.style!.fontWeight, isNot(FontWeight.w600));
  });
}
