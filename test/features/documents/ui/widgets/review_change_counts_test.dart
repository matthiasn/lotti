import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/features/documents/ui/widgets/review_change_counts.dart';

import '../../../../widget_test_utils.dart';

void main() {
  Future<void> pump(WidgetTester tester, MarkdownBlockDiffStats stats) =>
      tester.pumpWidget(
        makeTestableWidgetWithScaffold(ReviewChangeCounts(stats: stats)),
      );

  List<DsPill> pills(WidgetTester tester) =>
      tester.widgetList<DsPill>(find.byType(DsPill)).toList();

  testWidgets('every kind of change gets a pill with its count and the '
      "review gutter's own mark, in the order added, removed, rewritten", (
    tester,
  ) async {
    await pump(
      tester,
      const MarkdownBlockDiffStats(added: 3, removed: 1, rewritten: 2),
    );

    expect(
      pills(tester).map((pill) => ((pill.leading! as Icon).icon, pill.label)),
      [
        (LottiIcons.add, '3'),
        (LottiIcons.remove, '1'),
        (LottiIcons.compare, '2'),
      ],
    );
  });

  testWidgets('each pill is tinted in the diff colour of its kind, its '
      'mark in the same ink', (tester) async {
    await pump(
      tester,
      const MarkdownBlockDiffStats(added: 1, removed: 1, rewritten: 1),
    );

    final diff = tester
        .element(find.byType(ReviewChangeCounts))
        .designTokens
        .colors
        .diff;
    expect(pills(tester).map((pill) => pill.color), [
      diff.added.color,
      diff.removed.color,
      diff.replaced.color,
    ]);
    expect(
      pills(tester).map((pill) => (pill.leading! as Icon).color),
      pills(tester).map((pill) => pill.color),
    );
    expect(
      pills(tester).map((pill) => pill.variant).toSet(),
      {DsPillVariant.tinted},
    );
  });

  testWidgets('a kind that did not happen has no pill', (tester) async {
    await pump(
      tester,
      const MarkdownBlockDiffStats(added: 0, removed: 4, rewritten: 0),
    );

    expect(pills(tester).map((pill) => pill.label), ['4']);
    expect((pills(tester).single.leading! as Icon).icon, LottiIcons.remove);
  });

  testWidgets('a version that changed nothing shows no pill at all', (
    tester,
  ) async {
    await pump(
      tester,
      const MarkdownBlockDiffStats(added: 0, removed: 0, rewritten: 0),
    );

    expect(find.byType(DsPill), findsNothing);
  });

  testWidgets('a screen reader hears all three counts as one sentence, '
      'zeroes included, and not the pills one by one', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      const MarkdownBlockDiffStats(added: 2, removed: 0, rewritten: 1),
    );

    expect(
      find.bySemanticsLabel('2 added, 0 removed, 1 rewritten'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('2'), findsNothing);
    handle.dispose();
  });
}
