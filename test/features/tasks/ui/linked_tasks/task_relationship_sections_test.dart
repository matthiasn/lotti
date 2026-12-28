import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/task_relationship_sections.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../test_helper.dart';

void main() {
  TaskLinkEntry entry({
    required String id,
    required String title,
    required TaskLinkKind kind,
    required TaskLinkDirection direction,
    TaskStatus? status,
  }) => TaskLinkEntry(
    linkId: 'link-$id',
    task: TestTaskFactory.create(id: id, title: title, status: status),
    kind: kind,
    direction: direction,
  );

  Future<List<TaskLinkEntry>> pumpSections(
    WidgetTester tester,
    TaskLinkGroups groups, {
    Map<String, String> oneLinersByTaskId = const {},
    int? maxRows,
    bool tapEdits = false,
  }) async {
    final edited = <TaskLinkEntry>[];
    await tester.pumpWidget(
      WidgetTestBench(
        child: TaskRelationshipSections(
          groups: groups,
          oneLinersByTaskId: oneLinersByTaskId,
          maxRows: maxRows,
          tapEdits: tapEdits,
          onEdit: edited.add,
        ),
      ),
    );
    return edited;
  }

  group('TaskRelationshipSections', () {
    testWidgets('passes the batched one-liner into its linked row', (
      tester,
    ) async {
      await pumpSections(
        tester,
        TaskLinkGroups(
          flat: const [],
          typed: [
            entry(
              id: 'blocker',
              title: 'Blocker Task',
              kind: TaskLinkKind.blocks,
              direction: TaskLinkDirection.incoming,
            ),
          ],
        ),
        oneLinersByTaskId: const {'blocker': 'Unblocks the launch review'},
      );

      final row = tester.widget<LinkedTaskRow>(find.byType(LinkedTaskRow));
      expect(row.data.oneLiner, 'Unblocks the launch review');
    });

    testWidgets('renders nothing without links', (
      tester,
    ) async {
      await pumpSections(tester, TaskLinkGroups.empty);

      expect(find.text('Blocked by'), findsNothing);
      expect(find.byType(Divider), findsNothing);
    });

    testWidgets(
      'renders split Blocked-by/Blocks sections with no per-row caption',
      (tester) async {
        await pumpSections(
          tester,
          TaskLinkGroups(
            flat: const [],
            typed: [
              entry(
                id: 'blocker',
                title: 'Blocker Task',
                kind: TaskLinkKind.blocks,
                direction: TaskLinkDirection.incoming,
              ),
              entry(
                id: 'blocked',
                title: 'Blocked Task',
                kind: TaskLinkKind.blocks,
                direction: TaskLinkDirection.outgoing,
              ),
            ],
          ),
        );

        // Each direction is its own section, titled with the very phrase the
        // picker offers for it.
        expect(find.text('Blocked by'), findsOneWidget);
        expect(find.text('Blocks'), findsOneWidget);
        expect(find.text('Blocker Task'), findsOneWidget);
        expect(find.text('Blocked Task'), findsOneWidget);
      },
    );

    testWidgets(
      'splits a bidirectional kind into one section per direction, each '
      'titled with that direction own phrase',
      (tester) async {
        await pumpSections(
          tester,
          TaskLinkGroups(
            flat: const [],
            typed: [
              entry(
                id: 'followup-out',
                title: 'Outgoing Follow-up',
                kind: TaskLinkKind.followsUp,
                direction: TaskLinkDirection.outgoing,
              ),
              entry(
                id: 'followup-in',
                title: 'Incoming Follow-up',
                kind: TaskLinkKind.followsUp,
                direction: TaskLinkDirection.incoming,
              ),
            ],
          ),
        );

        // Two direction-specific headers, not one merged "Follow-ups" group.
        expect(find.text('Follows up on'), findsOneWidget);
        expect(find.text('Follow-up'), findsOneWidget);
        expect(find.text('Follow-ups'), findsNothing);
        // Each row sits under its own header, so no row repeats the phrase.
        expect(find.text('Outgoing Follow-up'), findsOneWidget);
        expect(find.text('Incoming Follow-up'), findsOneWidget);
      },
    );

    testWidgets(
      'orders sections Blocked by first, then by kind and direction, '
      'skipping every empty one',
      (tester) async {
        await pumpSections(
          tester,
          TaskLinkGroups(
            flat: const [],
            typed: [
              entry(
                id: 'supersedes-1',
                title: 'Supersedes entry',
                kind: TaskLinkKind.supersedes,
                direction: TaskLinkDirection.incoming,
              ),
              entry(
                id: 'blockedby-1',
                title: 'Blocked-by entry',
                kind: TaskLinkKind.blocks,
                direction: TaskLinkDirection.incoming,
              ),
              entry(
                id: 'fixes-1',
                title: 'Fixes entry',
                kind: TaskLinkKind.fixes,
                direction: TaskLinkDirection.incoming,
              ),
            ],
          ),
        );

        const allHeaders = [
          'Blocks',
          'Blocked by',
          'Follows up on',
          'Follow-up',
          'Duplicate of',
          'Duplicated by',
          'Fixes',
          'Fixed by',
          'Replaces',
          'Replaced by',
        ];
        final headers = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .where(allHeaders.contains)
            .toList();

        // Blocked-by leads; the two incoming entries render their inverse
        // phrases; the outgoing counterpart sections stay absent.
        expect(headers, ['Blocked by', 'Fixed by', 'Replaced by']);
      },
    );

    testWidgets(
      'accents only the Blocked-by header, leaving every other section and '
      'row neutral',
      (tester) async {
        await pumpSections(
          tester,
          TaskLinkGroups(
            flat: const [],
            typed: [
              entry(
                id: 'blocker',
                title: 'Blocker Task',
                kind: TaskLinkKind.blocks,
                direction: TaskLinkDirection.incoming,
              ),
              entry(
                id: 'blocked',
                title: 'Blocked Task',
                kind: TaskLinkKind.blocks,
                direction: TaskLinkDirection.outgoing,
              ),
            ],
          ),
        );

        final headers = tester
            .widgetList<LinkedTaskSectionHeader>(
              find.byType(LinkedTaskSectionHeader),
            )
            .toList();
        final blockedBy = headers.firstWhere((h) => h.title == 'Blocked by');
        final blocks = headers.firstWhere((h) => h.title == 'Blocks');

        expect(blockedBy.accent, isNotNull);
        expect(blocks.accent, isNull);
        // The accent brings a leading glyph tying the section to the header
        // chip; it is the only one on the card.
        expect(find.byIcon(LottiIcons.block), findsOneWidget);
      },
    );

    testWidgets('plain links close the list, under a heading of their own', (
      tester,
    ) async {
      await pumpSections(
        tester,
        TaskLinkGroups(
          flat: [
            entry(
              id: 'plain',
              title: 'Plain link',
              kind: TaskLinkKind.basic,
              direction: TaskLinkDirection.incoming,
            ),
          ],
          typed: [
            entry(
              id: 'follow',
              title: 'Next step',
              kind: TaskLinkKind.followsUp,
              direction: TaskLinkDirection.incoming,
            ),
          ],
        ),
      );

      final tops = [
        for (final text in ['Follow-up', 'Next step', 'Related', 'Plain link'])
          tester.getTopLeft(find.text(text)).dy,
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('a heading stands right on top of its first task, on the same '
        'left edge', (tester) async {
      await pumpSections(
        tester,
        TaskLinkGroups(
          flat: const [],
          typed: [
            entry(
              id: 'follow',
              title: 'Next step',
              kind: TaskLinkKind.followsUp,
              direction: TaskLinkDirection.incoming,
            ),
          ],
        ),
      );

      final heading = tester.getRect(find.text('Follow-up'));
      final title = tester.getRect(find.text('Next step'));
      expect(title.left, heading.left);
      expect(title.top - heading.bottom, dsTokensLight.spacing.step2);
    });

    testWidgets('maxRows counts over all groups and leaves no empty heading', (
      tester,
    ) async {
      TaskLinkEntry follow(int i) => entry(
        id: 'follow-$i',
        title: 'Step $i',
        kind: TaskLinkKind.followsUp,
        direction: TaskLinkDirection.incoming,
      );
      await pumpSections(
        tester,
        TaskLinkGroups(
          flat: [
            entry(
              id: 'plain',
              title: 'Plain link',
              kind: TaskLinkKind.basic,
              direction: TaskLinkDirection.outgoing,
            ),
          ],
          typed: [follow(1), follow(2), follow(3)],
        ),
        maxRows: 2,
      );

      expect(find.byType(LinkedTaskRow), findsNWidgets(2));
      expect(find.text('Step 3'), findsNothing);
      expect(find.text('Related'), findsNothing);
    });

    testWidgets('a long press or right click edits that link', (tester) async {
      final blocker = entry(
        id: 'blocker',
        title: 'Blocker Task',
        kind: TaskLinkKind.blocks,
        direction: TaskLinkDirection.incoming,
      );
      final edited = await pumpSections(
        tester,
        TaskLinkGroups(flat: const [], typed: [blocker]),
      );

      await tester.longPress(find.text('Blocker Task'));
      expect(edited, [blocker]);

      await tester.tap(
        find.text('Blocker Task'),
        buttons: kSecondaryButton,
      );
      expect(edited, [blocker, blocker]);
    });

    testWidgets('a tap edits too where the list is there for editing', (
      tester,
    ) async {
      final blocker = entry(
        id: 'blocker',
        title: 'Blocker Task',
        kind: TaskLinkKind.blocks,
        direction: TaskLinkDirection.incoming,
      );
      final edited = await pumpSections(
        tester,
        TaskLinkGroups(flat: const [], typed: [blocker]),
        tapEdits: true,
      );

      await tester.tap(find.text('Blocker Task'));

      expect(edited, [blocker]);
    });

    testWidgets(
      'a section label sits closer to the rows it labels than to the section '
      'above it, without floating the two apart',
      (tester) async {
        await pumpSections(
          tester,
          TaskLinkGroups(
            flat: const [],
            typed: [
              entry(
                id: 'followup-out',
                title: 'Outgoing Follow-up',
                kind: TaskLinkKind.followsUp,
                direction: TaskLinkDirection.outgoing,
              ),
              entry(
                id: 'followup-in',
                title: 'Incoming Follow-up',
                kind: TaskLinkKind.followsUp,
                direction: TaskLinkDirection.incoming,
              ),
            ],
          ),
        );

        EdgeInsets insetsOf(String title) => tester
            .widget<Padding>(
              find.ancestor(
                of: find.text(title),
                matching: find.descendant(
                  of: find.byType(LinkedTaskSectionHeader),
                  matching: find.byType(Padding),
                ),
              ),
            )
            .padding
            .resolve(TextDirection.ltr);

        final first = insetsOf('Follows up on');
        final second = insetsOf('Follow-up');

        // The gap below a label is its own bottom inset plus the small list
        // row's top padding. A between-section label has to clear that to
        // group downward — and must not clear it by much, or the section
        // separator becomes the largest empty band on the card.
        const rowTopPadding = 8.0; // DesignSystemListItemSize.small
        final gapBelow = second.bottom + rowTopPadding;
        expect(second.top, greaterThan(gapBelow));
        expect(second.top, lessThanOrEqualTo(gapBelow * 1.5));

        // The card already keeps the first label clear of its top edge.
        expect(first.top, lessThan(second.top));
      },
    );

    testWidgets(
      'the blocked-by accent drops once every blocker is closed — a closed '
      'blocker releases the dependent, so amber there claims something the '
      'header has already retracted',
      (tester) async {
        await pumpSections(
          tester,
          TaskLinkGroups(
            flat: const [],
            typed: [
              entry(
                id: 'blocker',
                title: 'Finished Blocker',
                kind: TaskLinkKind.blocks,
                direction: TaskLinkDirection.incoming,
                status: TaskStatus.done(
                  id: 's',
                  createdAt: DateTime(2024),
                  utcOffset: 0,
                ),
              ),
            ],
          ),
        );

        expect(find.text('Blocked by'), findsOneWidget);
        expect(find.byIcon(LottiIcons.block), findsNothing);
      },
    );
  });
}
