import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/features/documents/logic/rewrite_word_marks.dart';
import 'package:lotti/features/documents/ui/widgets/review_block_cell.dart';
import 'package:lotti/features/documents/ui/widgets/review_block_row.dart';
import 'package:lotti/features/documents/ui/widgets/review_side_head.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  Future<void> pumpRow(
    WidgetTester tester,
    MarkdownBlockPair pair, {
    int? baseVersion = 3,
    int version = 4,
    bool stacked = false,
    bool byAgent = false,
  }) => tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      SizedBox(
        width: 960,
        child: ReviewBlockRow(
          pair: pair,
          baseVersion: baseVersion,
          version: version,
          noTextLabel: 'No text yet',
          stacked: stacked,
          byAgent: byAgent,
        ),
      ),
    ),
  );

  const feed = 'Feed the penguins at noon.';

  testWidgets('an unchanged row has no mark and nothing extra to say', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpRow(
      tester,
      const MarkdownBlockPair(
        kind: MarkdownBlockChange.same,
        base: feed,
        proposed: feed,
      ),
    );

    expect(find.byKey(ReviewBlockRowKeys.gutter), findsNothing);
    expect(find.textContaining(feed), findsNWidgets(2));
    expect(find.bySemanticsLabel(RegExp('this version')), findsNothing);
    semantics.dispose();
  });

  for (final (pair, icon, label, slot) in [
    (
      const MarkdownBlockPair(kind: MarkdownBlockChange.added, proposed: feed),
      LottiIcons.add,
      'Added in this version',
      'Not in v3',
    ),
    (
      const MarkdownBlockPair(kind: MarkdownBlockChange.removed, base: feed),
      LottiIcons.remove,
      'Removed in this version',
      'Not in v4',
    ),
    (
      const MarkdownBlockPair(
        kind: MarkdownBlockChange.rewritten,
        base: feed,
        proposed: 'Feed the penguins at one.',
      ),
      LottiIcons.compare,
      'Rewritten in this version',
      null,
    ),
  ]) {
    testWidgets('a ${pair.kind.name} row carries its mark and says so', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpRow(tester, pair);

      final gutter = tester.widget<Icon>(find.byKey(ReviewBlockRowKeys.gutter));
      expect(gutter.icon, icon);
      final diff = tester
          .element(find.byType(ReviewBlockRow))
          .designTokens
          .colors
          .diff;
      expect(gutter.color, switch (pair.kind) {
        MarkdownBlockChange.added => diff.added.color,
        MarkdownBlockChange.removed => diff.removed.color,
        _ => diff.replaced.color,
      });
      // The row's node leads with what changed, then reads its text.
      expect(find.bySemanticsLabel(RegExp('^$label')), findsOneWidget);
      if (slot != null) expect(find.text(slot), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('over a document with no text, the empty side says so', (
    tester,
  ) async {
    await pumpRow(
      tester,
      const MarkdownBlockPair(kind: MarkdownBlockChange.added, proposed: feed),
      baseVersion: null,
    );

    expect(find.text('No text yet'), findsOneWidget);
  });

  testWidgets('a rewritten row is one band: a short side stands as tall as '
      'a long one, side by side', (tester) async {
    await pumpRow(
      tester,
      MarkdownBlockPair(
        kind: MarkdownBlockChange.rewritten,
        base: feed,
        proposed: List.filled(12, 'Feed the penguins at one.').join(' '),
      ),
    );

    final cells = find.byType(ReviewBlockCell);
    final left = tester.getRect(cells.at(0));
    final right = tester.getRect(cells.at(1));
    expect(left.top, right.top);
    expect(left.bottom, right.bottom);
    expect(left.right, lessThan(right.left));
  });

  testWidgets('an unchanged row keeps each side its own height', (
    tester,
  ) async {
    await pumpRow(
      tester,
      const MarkdownBlockPair(
        kind: MarkdownBlockChange.same,
        base: feed,
        proposed: feed,
      ),
    );

    expect(find.byType(IntrinsicHeight), findsNothing);
  });

  group('stacked, for a pane too narrow for two columns', () {
    List<ReviewBlockCell> cells(WidgetTester tester) => tester
        .widgetList<ReviewBlockCell>(find.byType(ReviewBlockCell))
        .toList();

    testWidgets('an unchanged block shows once, on no surface', (
      tester,
    ) async {
      await pumpRow(
        tester,
        const MarkdownBlockPair(
          kind: MarkdownBlockChange.same,
          base: feed,
          proposed: feed,
        ),
        stacked: true,
      );

      expect(
        cells(tester).map((cell) => (cell.kind, cell.block)),
        [(MarkdownBlockChange.same, feed)],
      );
    });

    testWidgets('a rewritten block shows its old text, quiet, under '
        '"Before" above its new text under "After" — both on the rewrite '
        'surface, under one mark', (tester) async {
      const one = 'Feed the penguins at one.';
      await pumpRow(
        tester,
        const MarkdownBlockPair(
          kind: MarkdownBlockChange.rewritten,
          base: feed,
          proposed: one,
        ),
        stacked: true,
      );

      // Red and green keep meaning removed and added at every width.
      final marked = markRewrittenWords(feed, one);
      expect(
        cells(tester).map((cell) => (cell.kind, cell.block, cell.quiet)),
        [
          (MarkdownBlockChange.rewritten, marked.base, true),
          (MarkdownBlockChange.rewritten, marked.proposed, false),
        ],
      );
      expect(
        tester.getTopLeft(find.text('Before')).dy,
        lessThan(tester.getTopLeft(find.byType(ReviewBlockCell).at(0)).dy),
      );
      expect(
        tester.getTopLeft(find.text('After')).dy,
        lessThan(tester.getTopLeft(find.byType(ReviewBlockCell).at(1)).dy),
      );
      final found = find.byType(ReviewBlockCell);
      expect(
        tester.getRect(found.at(0)).bottom,
        lessThanOrEqualTo(tester.getRect(found.at(1)).top),
      );
      expect(find.byKey(ReviewBlockRowKeys.gutter), findsOneWidget);
    });

    for (final pair in const [
      MarkdownBlockPair(kind: MarkdownBlockChange.added, proposed: feed),
      MarkdownBlockPair(kind: MarkdownBlockChange.removed, base: feed),
    ]) {
      testWidgets('${pair.kind.name}: its one block, and no empty slot', (
        tester,
      ) async {
        await pumpRow(tester, pair, stacked: true);

        expect(
          cells(tester).map((cell) => (cell.kind, cell.block)),
          [(pair.kind, feed)],
        );
        expect(find.textContaining('Not in'), findsNothing);
      });
    }

    List<(bool, int?)> heads(WidgetTester tester) => tester
        .widgetList<ReviewSideHead>(find.byType(ReviewSideHead))
        .map((head) => (head.after, head.number))
        .toList();

    testWidgets("a removed block says it is the earlier version's: "
        "'Before' with that version's tag, over the block", (tester) async {
      await pumpRow(
        tester,
        const MarkdownBlockPair(kind: MarkdownBlockChange.removed, base: feed),
        stacked: true,
      );

      expect(heads(tester), [(false, 3)]);
      expect(
        tester.getRect(find.byType(ReviewSideHead)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(ReviewBlockCell)).top),
      );
    });

    testWidgets("an added block says it is the later version's: 'After' "
        "with that version's tag", (tester) async {
      await pumpRow(
        tester,
        const MarkdownBlockPair(
          kind: MarkdownBlockChange.added,
          proposed: feed,
        ),
        stacked: true,
      );

      expect(heads(tester), [(true, 4)]);
    });

    testWidgets('a rewritten block heads each half with its side and its '
        'version', (tester) async {
      await pumpRow(
        tester,
        const MarkdownBlockPair(
          kind: MarkdownBlockChange.rewritten,
          base: feed,
          proposed: 'Feed the penguins at one.',
        ),
        stacked: true,
      );

      expect(heads(tester), [(false, 3), (true, 4)]);
    });

    testWidgets('an unchanged block carries no head', (tester) async {
      await pumpRow(
        tester,
        const MarkdownBlockPair(
          kind: MarkdownBlockChange.same,
          base: feed,
          proposed: feed,
        ),
        stacked: true,
      );

      expect(find.byType(ReviewSideHead), findsNothing);
    });

    testWidgets('over a document that had no text, the earlier head carries '
        'no tag', (tester) async {
      await pumpRow(
        tester,
        const MarkdownBlockPair(
          kind: MarkdownBlockChange.rewritten,
          base: feed,
          proposed: 'Feed the penguins at one.',
        ),
        stacked: true,
        baseVersion: null,
      );

      expect(heads(tester), [(false, null), (true, 4)]);
    });

    for (final pair in const [
      MarkdownBlockPair(kind: MarkdownBlockChange.added, proposed: feed),
      MarkdownBlockPair(kind: MarkdownBlockChange.removed, base: feed),
      MarkdownBlockPair(
        kind: MarkdownBlockChange.rewritten,
        base: feed,
        proposed: 'Feed the penguins at one.',
      ),
    ]) {
      testWidgets('${pair.kind.name}: the gutter mark sits level with the '
          'block, under its head', (tester) async {
        await pumpRow(tester, pair, stacked: true);

        final mark = tester.getRect(find.byKey(ReviewBlockRowKeys.gutter));
        expect(
          mark.top,
          greaterThanOrEqualTo(
            tester.getRect(find.byType(ReviewSideHead).first).bottom,
          ),
        );
        expect(
          mark.top,
          greaterThanOrEqualTo(
            tester.getRect(find.byType(ReviewBlockCell).first).top,
          ),
        );
      });
    }
  });

  group('the geometry the review shares', () {
    testWidgets('the gutter is the mark and the gap after it, and the text '
        'edge is a cell inset past it', (tester) async {
      await pumpRow(
        tester,
        const MarkdownBlockPair(kind: MarkdownBlockChange.removed, base: feed),
      );

      final tokens = tester.element(find.byType(ReviewBlockRow)).designTokens;
      final row = tester.getRect(find.byType(ReviewBlockRow));
      final cell = tester.getRect(find.byType(ReviewBlockCell).first);
      expect(cell.left - row.left, ReviewBlockRow.gutterWidth(tokens));
      expect(
        tester.getRect(find.textContaining('Feed the penguins')).left -
            row.left,
        ReviewBlockRow.textEdge(tokens),
      );
    });
  });

  testWidgets('an added or removed row stands as one band: its empty slot '
      'is as tall as the block beside it', (tester) async {
    await pumpRow(
      tester,
      MarkdownBlockPair(
        kind: MarkdownBlockChange.removed,
        base: List.filled(8, feed).join(' '),
      ),
    );

    final cells = find.byType(ReviewBlockCell);
    expect(
      tester.getSize(cells.at(1)).height,
      tester.getSize(cells.at(0)).height,
    );
  });

  testWidgets("stacked, the new half of the agent's version wears its "
      'spark; one the user wrote does not', (tester) async {
    const pair = MarkdownBlockPair(
      kind: MarkdownBlockChange.rewritten,
      base: feed,
      proposed: 'Feed the penguins at one.',
    );

    await pumpRow(tester, pair, stacked: true, byAgent: true);
    expect(find.byIcon(LottiIcons.aiSpark), findsOneWidget);
    // On the later half only.
    expect(
      tester
          .widgetList<ReviewSideHead>(find.byType(ReviewSideHead))
          .map((head) => head.byAgent),
      [false, true],
    );

    await pumpRow(tester, pair, stacked: true);
    expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
    expect(find.text('After'), findsOneWidget);
  });

  for (final stacked in [false, true]) {
    testWidgets(
      'a rewrite strikes through the words it dropped, in the removed ink, '
      'and underlines the ones it brought, in the added ink'
      '${stacked ? ', stacked' : ''}',
      (tester) async {
        await pumpRow(
          tester,
          const MarkdownBlockPair(
            kind: MarkdownBlockChange.rewritten,
            base: 'The colony of 37 penguins.',
            proposed: 'The colony of 38 penguins.',
          ),
          stacked: stacked,
        );

        TextStyle? styleOf(String word) {
          TextStyle? found;
          for (final text in tester.widgetList<RichText>(
            find.descendant(
              of: find.byType(ReviewBlockCell),
              matching: find.byType(RichText),
            ),
          )) {
            text.text.visitChildren((span) {
              if (span is TextSpan && span.text == word) found = span.style;
              return found == null;
            });
          }
          return found;
        }

        final diff = tester
            .element(find.byType(ReviewBlockRow))
            .designTokens
            .colors
            .diff;
        expect(styleOf('37')?.decoration, TextDecoration.lineThrough);
        expect(styleOf('37')?.decorationColor, diff.removed.color);
        expect(styleOf('38')?.decoration, TextDecoration.underline);
        expect(styleOf('38')?.decorationColor, diff.added.color);
      },
    );
  }
}
