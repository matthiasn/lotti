import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/relationship_type_selector.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_helper.dart';

void main() {
  Future<BuildContext> pumpContext(WidgetTester tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      WidgetTestBench(
        child: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return captured;
  }

  group('relationshipPhrasePair', () {
    testWidgets('returns the (primary, inverse) pair for every directional '
        'type', (tester) async {
      final context = await pumpContext(tester);

      expect(
        relationshipPhrasePair(context, EntryLinkType.blocks),
        ('Blocks', 'Blocked by'),
      );
      expect(
        relationshipPhrasePair(context, EntryLinkType.followsUp),
        ('Follows up on', 'Follow-up'),
      );
      expect(
        relationshipPhrasePair(context, EntryLinkType.duplicates),
        ('Duplicate of', 'Duplicated by'),
      );
      expect(
        relationshipPhrasePair(context, EntryLinkType.fixes),
        ('Fixes', 'Fixed by'),
      );
      expect(
        relationshipPhrasePair(context, EntryLinkType.supersedes),
        ('Replaces', 'Replaced by'),
      );
    });

    testWidgets(
      'returns null for basic/rating/project/relationship/charter/goal — '
      'no phrasing choice',
      (tester) async {
        final context = await pumpContext(tester);

        expect(relationshipPhrasePair(context, EntryLinkType.basic), isNull);
        expect(relationshipPhrasePair(context, EntryLinkType.rating), isNull);
        expect(relationshipPhrasePair(context, EntryLinkType.project), isNull);
        expect(
          relationshipPhrasePair(context, EntryLinkType.relationship),
          isNull,
        );
        expect(
          relationshipPhrasePair(context, EntryLinkType.charter),
          isNull,
        );
        expect(relationshipPhrasePair(context, EntryLinkType.goal), isNull);
      },
    );
  });

  // Pure DirectedRelation semantics live in
  // test/classes/directed_relation_test.dart; this file covers
  // only the localized phrasing and the sheet.
  group('directedRelationLabel', () {
    testWidgets('labels each option with its own directed phrase', (
      tester,
    ) async {
      final context = await pumpContext(tester);

      String label(EntryLinkType type, {bool inverse = false}) =>
          directedRelationLabel(
            context,
            DirectedRelation(type, inverse: inverse),
          );

      expect(label(EntryLinkType.basic), 'Related');
      expect(label(EntryLinkType.blocks), 'Blocks');
      expect(label(EntryLinkType.blocks, inverse: true), 'Blocked by');
      expect(label(EntryLinkType.supersedes), 'Replaces');
      expect(
        label(EntryLinkType.supersedes, inverse: true),
        'Replaced by',
      );
    });
  });

  testWidgets('every relation has a sentence of its own', (tester) async {
    final context = await pumpContext(tester);

    final sentences = [
      for (final relation in relationshipDirectedOptions)
        directedRelationSentence(context, relation),
    ];

    expect(sentences.toSet(), hasLength(relationshipDirectedOptions.length));
    expect(
      directedRelationSentence(
        context,
        const DirectedRelation(EntryLinkType.blocks, inverse: true),
      ),
      'It has to be done before this task',
    );
    expect(
      directedRelationSentence(
        context,
        const DirectedRelation(EntryLinkType.blocks),
      ),
      'This task has to be done before it',
    );
  });

  testWidgets('links that are no task relation read as plainly related', (
    tester,
  ) async {
    final context = await pumpContext(tester);

    for (final type in [
      EntryLinkType.rating,
      EntryLinkType.project,
      EntryLinkType.relationship,
      EntryLinkType.charter,
      EntryLinkType.goal,
    ]) {
      expect(
        directedRelationSentence(context, DirectedRelation(type)),
        'They are just related',
        reason: type.name,
      );
    }
  });

  group('showRelationshipSheet', () {
    late Future<RelationshipChoice?> answer;

    Future<void> open(
      WidgetTester tester, {
      String? otherTaskTitle,
      bool canRemove = false,
    }) async {
      final context = await pumpContext(tester);
      answer = showRelationshipSheet(
        context: context,
        selected: const DirectedRelation(EntryLinkType.fixes),
        otherTaskTitle: otherTaskTitle,
        canRemove: canRemove,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('lists all eleven, the current one selected', (tester) async {
      await open(tester);

      final rows = tester
          .widgetList<DesignSystemSelectionRow>(
            find.byType(DesignSystemSelectionRow),
          )
          .toList();
      expect(rows, hasLength(relationshipDirectedOptions.length));
      expect(rows.where((row) => row.selected).map((row) => row.title), [
        'This task fixes it',
      ]);
      expect(find.text('Remove link'), findsNothing);
    });

    testWidgets('a tap answers and closes', (tester) async {
      await open(tester);

      await tester.tap(find.text('It comes after this task'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        await answer,
        isA<RelationChosen>().having(
          (choice) => choice.relation,
          'relation',
          const DirectedRelation(EntryLinkType.followsUp, inverse: true),
        ),
      );
      expect(find.text('How are they related?'), findsNothing);
    });

    testWidgets('for an existing link it names the task and can remove it', (
      tester,
    ) async {
      await open(tester, otherTaskTitle: 'Order pebbles', canRemove: true);
      expect(find.text('Order pebbles'), findsOneWidget);

      await tester.ensureVisible(find.text('Remove link'));
      await tester.pump();
      await tester.tap(find.text('Remove link'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(await answer, isA<LinkRemovalChosen>());
    });
  });
}
