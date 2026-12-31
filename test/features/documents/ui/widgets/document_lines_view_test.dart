import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/ui/widgets/document_lines_view.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    List<DocumentLine> lines, {
    DocumentLine? picked,
    ValueChanged<DocumentLine>? onPick,
    ValueChanged<DocumentLine>? onDecide,
    Key? changedKey,
  }) => tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      DocumentLinesView(
        lines: lines,
        picked: picked,
        onPick: onPick,
        onDecide: onDecide,
        changedKey: changedKey,
      ),
    ),
  );

  DsTokens tokens(WidgetTester tester) =>
      tester.element(find.byType(DocumentLinesView)).designTokens;

  Material line(WidgetTester tester, int index) =>
      tester.widget(find.byKey(DocumentLinesKeys.line(index)));

  /// The style [words] are painted in.
  TextStyle styleOf(WidgetTester tester, String words) {
    TextStyle? found;
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      void visit(InlineSpan span, TextStyle inherited) {
        if (span is! TextSpan) return;
        final style = inherited.merge(span.style);
        if (span.text?.contains(words) ?? false) found ??= style;
        for (final child in span.children ?? const <InlineSpan>[]) {
          visit(child, style);
        }
      }

      visit(text.text, const TextStyle());
    }
    return found!;
  }

  testWidgets('words that went are struck through, words that came are '
      'underlined, and the first change can be found', (tester) async {
    const changed = Key('changed');
    await show(
      tester,
      documentLines(
        'Dear keeper.\n\nTwo spare heaters for the nursery.',
        base: 'Dear keeper.\n\nOne spare heaters for the nursery.',
      ),
      changedKey: changed,
    );

    expect(styleOf(tester, 'One').decoration, TextDecoration.lineThrough);
    expect(styleOf(tester, 'Two').decoration, TextDecoration.underline);
    expect(
      styleOf(tester, 'nursery').decoration,
      isNot(TextDecoration.underline),
    );
    expect(
      find.descendant(
        of: find.byKey(changed),
        matching: find.byKey(DocumentLinesKeys.line(1)),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a numbered list counts on over its lines', (tester) async {
    await show(tester, documentLines('1. Ice\n1. Fish\n1. Heater'));
    expect(
      tester
          .widgetList<AgentMarkdownView>(find.byType(AgentMarkdownView))
          .map((view) => view.text),
      ['1. Ice', '2. Fish', '3. Heater'],
    );
  });

  testWidgets('a tapped line is handed over, and shows that it is the picked '
      'one; one that is gone cannot be tapped', (tester) async {
    final lines = documentLines('Kept.', base: 'Kept.\n\nGone for good.');
    final picked = <DocumentLine>[];
    await show(tester, lines, onPick: picked.add);
    await tester.tap(find.byKey(DocumentLinesKeys.line(0)));
    await tester.tap(
      find.byKey(DocumentLinesKeys.line(1)),
      warnIfMissed: false,
    );
    expect(picked, [lines.first]);

    await show(tester, lines, picked: lines.first, onPick: picked.add);
    expect(line(tester, 0).color, tokens(tester).colors.surface.selected);
    expect(line(tester, 1).color, Colors.transparent);
    BorderSide edge(int index) =>
        (line(tester, index).shape! as RoundedRectangleBorder).side;
    expect(edge(0).color, tokens(tester).colors.interactive.enabled);
    expect(edge(1), BorderSide.none);
  });

  testWidgets('a point left open stands out and can be decided where someone '
      'can be asked', (tester) async {
    final lines = documentLines('> [!question] Who opens the door?');
    final decided = <DocumentLine>[];
    await show(tester, lines, onDecide: decided.add);
    expect(
      find.textContaining('[!question]', findRichText: true),
      findsNothing,
    );
    expect(
      line(tester, 0).color,
      tokens(tester).colors.diff.replaced.surface,
    );
    expect(find.text('Open question'), findsOneWidget);
    await tester.tap(find.byKey(DocumentLinesKeys.decide(0)));
    expect(decided, lines);

    await show(tester, lines);
    expect(find.byKey(DocumentLinesKeys.decide(0)), findsNothing);
  });

  testWidgets('code that changed is marked as a whole', (tester) async {
    await show(
      tester,
      documentLines('```\nnew\n```', base: '```\nold\n```'),
    );
    final diff = tokens(tester).colors.diff;
    expect(line(tester, 0).color, diff.removed.surface);
    expect(line(tester, 1).color, diff.added.surface);
    expect(find.text('Removed in this version'), findsOneWidget);
  });
}
