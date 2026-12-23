import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/projects_overview_models.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/projects/ui/model/project_list_detail_state.dart';
import 'package:lotti/features/projects/ui/widgets/project_list_shared.dart';
import 'package:lotti/features/projects/ui/widgets/showcase/showcase_palette.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../test_utils.dart';

void main() {
  Widget wrap(
    Widget child, {
    List<Override> overrides = const [],
    double width = 402,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    return ProviderScope(
      overrides: overrides,
      child: makeTestableWidget2(
        Theme(
          data: DesignSystemTheme.dark(),
          child: Scaffold(
            body: SizedBox(width: width, height: 900, child: child),
          ),
        ),
        mediaQueryData: MediaQueryData(
          size: Size(width, 1000),
          textScaler: textScaler,
        ),
      ),
    );
  }

  ProjectCategoryGroup makeGroupedProjectsSection() {
    final workCategory = makeTestProjectListData().categories.first;
    return ProjectCategoryGroup(
      categoryId: workCategory.id,
      category: workCategory,
      projects: [
        makeTestProjectListItemData(
          project: makeTestProject(
            id: 'p1',
            title: 'Project Alpha',
            categoryId: workCategory.id,
          ),
        ),
        makeTestProjectListItemData(
          project: makeTestProject(
            id: 'p2',
            title: 'Project Beta',
            categoryId: workCategory.id,
          ),
        ),
      ],
    );
  }

  group('ProjectGroupHeader', () {
    testWidgets('renders category tag and project count', (tester) async {
      final data = makeTestProjectListData();
      final group = ProjectListDetailState(
        data: data,
        filter: const ProjectsFilter(
          searchMode: ProjectsSearchMode.localText,
        ),
        selectedProjectId: 'p1',
      ).visibleGroups.first;

      await tester.pumpWidget(
        wrap(
          ProjectGroupHeader(group: group),
        ),
      );
      await tester.pump();

      expect(find.text('Work'), findsOneWidget);
      expect(find.text('1 project'), findsOneWidget);
    });

    testWidgets('constrains a long category before the count at 200% text', (
      tester,
    ) async {
      final data = makeTestProjectListData();
      final category = data.categories.first.copyWith(
        name: 'Interplanetary Penguin Habitat Safety Operations',
      );
      final group = ProjectCategoryGroup(
        categoryId: category.id,
        category: category,
        projects: [
          makeTestProjectListItemData(
            project: makeTestProject(categoryId: category.id),
            category: category,
          ),
        ],
      );

      await tester.pumpWidget(
        wrap(
          ProjectGroupHeader(group: group),
          width: 280,
          textScaler: const TextScaler.linear(2),
        ),
      );

      final labelRect = tester.getRect(find.text(category.name));
      final countRect = tester.getRect(find.text('1 project'));
      expect(labelRect.right, lessThan(countRect.left));
      expect(tester.takeException(), isNull);
    });
  });

  group('ProjectGroupSection', () {
    testWidgets('renders grouped project cards for the selected group', (
      tester,
    ) async {
      final data = makeTestProjectListData();
      final group = ProjectListDetailState(
        data: data,
        filter: const ProjectsFilter(
          searchMode: ProjectsSearchMode.localText,
        ),
        selectedProjectId: 'p1',
      ).visibleGroups.first;

      await tester.pumpWidget(
        wrap(
          ProjectGroupSection(
            group: group,
            selectedProjectId: 'p1',
            onProjectSelected: (_) {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Project Alpha'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('project-overview-row-p1')),
        findsOneWidget,
      );
    });

    for (final show in [true, false]) {
      testWidgets('hands showInferenceProfile=$show to every row', (
        tester,
      ) async {
        await tester.pumpWidget(
          wrap(
            ProjectGroupSection(
              group: makeGroupedProjectsSection(),
              selectedProjectId: null,
              showInferenceProfile: show,
              onProjectSelected: (_) {},
            ),
          ),
        );
        await tester.pump();

        final rows = tester.widgetList<ProjectRow>(find.byType(ProjectRow));
        expect(rows, hasLength(2));
        expect(rows.map((row) => row.showInferenceProfile), everyElement(show));
      });
    }

    testWidgets('collapses and restores a category without losing its header', (
      tester,
    ) async {
      final group = makeGroupedProjectsSection();
      await tester.pumpWidget(
        wrap(
          ProjectGroupSection(
            group: group,
            selectedProjectId: null,
            onProjectSelected: (_) {},
          ),
        ),
      );

      await tester.tap(find.text('Work'));
      await tester.pump();
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Project Alpha'), findsNothing);
      expect(find.byIcon(LottiIcons.expand), findsOneWidget);

      await tester.tap(find.text('Work'));
      await tester.pump();
      expect(find.text('Project Alpha'), findsOneWidget);
      expect(find.byIcon(LottiIcons.collapse), findsOneWidget);
    });

    testWidgets('the header trailing corner carries only the fold chevron', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ProjectGroupSection(
            group: makeGroupedProjectsSection(),
            selectedProjectId: null,
            onProjectSelected: (_) {},
          ),
        ),
      );

      expect(find.byType(DesignSystemIconAction), findsNothing);
      expect(find.byIcon(LottiIcons.map), findsNothing);
      expect(find.byIcon(LottiIcons.collapse), findsOneWidget);
    });

    testWidgets('centers the visible group header inside its 48dp tap target', (
      tester,
    ) async {
      final group = makeGroupedProjectsSection();
      await tester.pumpWidget(
        wrap(
          ProjectGroupSection(
            group: group,
            selectedProjectId: null,
            onProjectSelected: (_) {},
          ),
        ),
      );

      final headerRect = tester.getRect(find.byType(InkWell).first);
      final labelRect = tester.getRect(find.text('Work'));
      expect(headerRect.height, greaterThanOrEqualTo(TapTargets.minimum));
      expect(labelRect.center.dy, closeTo(headerRect.center.dy, 0.1));
    });

    testWidgets('renders the grouped card with the Figma border treatment', (
      tester,
    ) async {
      final group = makeGroupedProjectsSection();

      await tester.pumpWidget(
        wrap(
          ProjectGroupSection(
            group: group,
            selectedProjectId: null,
            onProjectSelected: (_) {},
          ),
        ),
      );
      await tester.pump();

      final cardFinder = find.byKey(
        ValueKey('project-group-card-${group.categoryId ?? 'unassigned'}'),
      );
      final decoration =
          tester.widget<DecoratedBox>(cardFinder).decoration as BoxDecoration;
      final border = decoration.border! as Border;
      final context = tester.element(cardFinder);

      expect(border.top.width, 1);
      expect(border.right.width, 1);
      expect(border.bottom.width, 1);
      expect(border.left.width, 1);
      expect(border.top.color, ShowcasePalette.border(context));
    });

    testWidgets(
      'keeps row backgrounds full-width while leaving row content inset',
      (tester) async {
        final group = makeGroupedProjectsSection();

        await tester.pumpWidget(
          wrap(
            ProjectGroupSection(
              group: group,
              selectedProjectId: null,
              onProjectSelected: (_) {},
            ),
          ),
        );
        await tester.pump();

        final cardFinder = find.byType(ClipRRect);
        final rowFinder = find.byKey(const ValueKey('project-overview-row-p1'));
        final titleFinder = find.text('Project Alpha');
        final cardTopLeft = tester.getTopLeft(cardFinder);
        final rowTopLeft = tester.getTopLeft(rowFinder);
        final titleTopLeft = tester.getTopLeft(titleFinder);

        expect(rowTopLeft.dx, cardTopLeft.dx);
        final tokens = tester.element(rowFinder).designTokens;
        expect(titleTopLeft.dx - rowTopLeft.dx, tokens.spacing.step4);
      },
    );

    testWidgets(
      'expands hovered row backgrounds to the full card segment',
      (
        tester,
      ) async {
        final group = makeGroupedProjectsSection();

        await tester.pumpWidget(
          wrap(
            ProjectGroupSection(
              group: group,
              selectedProjectId: null,
              onProjectSelected: (_) {},
            ),
          ),
        );
        await tester.pump();

        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        addTearDown(gesture.removePointer);
        await gesture.addPointer();
        await gesture.moveTo(
          tester.getCenter(
            find.byKey(const ValueKey('project-overview-row-p1')),
          ),
        );
        await tester.pump();

        final cardFinder = find.byType(ClipRRect);
        final backgroundFinder = find.byKey(
          const ValueKey('project-row-background-p1'),
        );
        final cardRect = tester.getRect(cardFinder);
        final backgroundRect = tester.getRect(backgroundFinder);

        expect(backgroundRect.left, cardRect.left);
        expect(backgroundRect.right, cardRect.right);
        final rowRect = tester.getRect(
          find.byKey(const ValueKey('project-overview-row-p1')),
        );
        expect(backgroundRect.top, rowRect.top);
        expect(backgroundRect.bottom, greaterThanOrEqualTo(rowRect.bottom));
      },
    );

    testWidgets(
      'keyboard focus uses the full-width hover background',
      (tester) async {
        final group = makeGroupedProjectsSection();

        await tester.pumpWidget(
          wrap(
            ProjectGroupSection(
              group: group,
              selectedProjectId: null,
              onProjectSelected: (_) {},
            ),
          ),
        );
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        final cardFinder = find.byType(ClipRRect);
        final backgroundFinder = find.byKey(
          const ValueKey('project-row-background-p1'),
        );
        final cardRect = tester.getRect(cardFinder);
        final backgroundRect = tester.getRect(backgroundFinder);
        final decoration =
            tester.widget<DecoratedBox>(backgroundFinder).decoration
                as BoxDecoration;
        final context = tester.element(backgroundFinder);

        expect(decoration.color, ShowcasePalette.hoverFill(context));
        expect(backgroundRect.left, cardRect.left);
        expect(backgroundRect.right, cardRect.right);
        expect(backgroundRect.top, cardRect.top);
      },
    );

    testWidgets(
      'hides the divider for hovered rows without changing section height',
      (tester) async {
        final group = makeGroupedProjectsSection();

        await tester.pumpWidget(
          wrap(
            ProjectGroupSection(
              group: group,
              selectedProjectId: null,
              onProjectSelected: (_) {},
            ),
          ),
        );
        await tester.pump();

        final sectionFinder = find.byType(ProjectGroupSection);
        final initialHeight = tester.getSize(sectionFinder).height;

        expect(
          find.byKey(const ValueKey('project-group-divider-0')),
          findsOneWidget,
        );

        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        addTearDown(gesture.removePointer);
        await gesture.addPointer();
        await gesture.moveTo(
          tester.getCenter(
            find.byKey(const ValueKey('project-overview-row-p1')),
          ),
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('project-group-divider-0')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('project-group-divider-slot-0')),
          findsOneWidget,
        );
        expect(
          tester
              .getSize(
                find.byKey(
                  const ValueKey('project-group-divider-slot-0'),
                ),
              )
              .height,
          BorderWidths.hairline,
        );
        expect(tester.getSize(sectionFinder).height, initialHeight);
      },
    );

    testWidgets(
      'hides the divider for selected rows without changing section height',
      (tester) async {
        final group = makeGroupedProjectsSection();

        await tester.pumpWidget(
          wrap(
            ProjectGroupSection(
              group: group,
              selectedProjectId: 'p1',
              onProjectSelected: (_) {},
            ),
          ),
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('project-group-divider-0')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('project-group-divider-slot-0')),
          findsOneWidget,
        );
      },
    );
  });

  group('ProjectGroupSection — hover after the group changes', () {
    testWidgets(
      'a hovered row that leaves the group does not come back highlighted',
      (tester) async {
        final group = makeGroupedProjectsSection();
        Widget section(ProjectCategoryGroup g) => wrap(
          ProjectGroupSection(
            group: g,
            selectedProjectId: null,
            onProjectSelected: (_) {},
          ),
        );

        await tester.pumpWidget(section(group));
        await tester.pump();

        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        addTearDown(gesture.removePointer);
        await gesture.addPointer();
        await gesture.moveTo(
          tester.getCenter(
            find.byKey(const ValueKey('project-overview-row-p2')),
          ),
        );
        await tester.pump();
        // Hovering the last row hides the divider above it.
        expect(
          find.byKey(const ValueKey('project-group-divider-slot-0')),
          findsOneWidget,
        );

        // A sync drops the hovered project. Its row unmounts without an
        // exit event, so the section must forget the hover itself.
        await tester.pumpWidget(
          section(
            ProjectCategoryGroup(
              categoryId: group.categoryId,
              category: group.category,
              projects: [group.projects.first],
            ),
          ),
        );
        await tester.pump();
        await gesture.moveTo(const Offset(1, 999));
        await tester.pump();

        // The project comes back while the pointer is elsewhere: nothing
        // is hovered, so the divider between the rows is drawn again.
        await tester.pumpWidget(section(group));
        await tester.pump();

        expect(
          find.byKey(const ValueKey('project-group-divider-0')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('project-group-divider-slot-0')),
          findsNothing,
        );
      },
    );
  });

  group('ProjectRow', () {
    testWidgets('Right opens the focused project and enters the detail pane', (
      tester,
    ) async {
      final item = makeTestProjectListItemData();
      final dividerFocusNode = FocusNode(debugLabel: 'test-divider');
      final detailFocusNode = FocusNode(debugLabel: 'test-project-detail');
      addTearDown(dividerFocusNode.dispose);
      addTearDown(detailFocusNode.dispose);
      var taps = 0;

      await tester.pumpWidget(
        wrap(
          AppCommandHost(
            handlers: const {},
            platform: TargetPlatform.windows,
            child: ListDetailFocusTraversal(
              debugLabel: 'projects-test',
              listPane: SizedBox(
                width: 360,
                child: ProjectRow(
                  item: item,
                  selected: false,
                  topOverlap: 0,
                  bottomOverlap: 0,
                  onHoverChanged: (_) {},
                  onTap: () => taps++,
                ),
              ),
              divider: Focus(
                focusNode: dividerFocusNode,
                child: const SizedBox(width: 3),
              ),
              detailPane: Align(
                alignment: Alignment.topLeft,
                child: TextButton(
                  focusNode: detailFocusNode,
                  onPressed: () {},
                  child: const Text('Project detail action'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(taps, 1);
      expect(detailFocusNode.hasFocus, isTrue);
      expect(dividerFocusNode.hasFocus, isFalse);
    });

    testWidgets('renders title, task progress, and status tag', (tester) async {
      final item = makeTestProjectListItemData();

      await tester.pumpWidget(
        wrap(
          ProjectRow(
            item: item,
            selected: false,
            topOverlap: 0,
            bottomOverlap: 0,
            onHoverChanged: (_) {},
            onTap: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Test Project'), findsOneWidget);
      expect(
        find.byKey(
          ValueKey('project-row-progress-ring-${item.project.meta.id}'),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(LottiIcons.checkAll), findsOneWidget);
    });

    testWidgets('a stale summary leads the meta line with Out of date', (
      tester,
    ) async {
      for (final stale in [true, false]) {
        final item = makeTestProjectListItemData().withAgentSidecar(
          oneLiner: null,
          hasProjectAgent: true,
          inferenceProfileName: null,
          inferenceProfileMissing: false,
          inferenceProfileLoaded: false,
          reportStale: stale,
        );
        await tester.pumpWidget(
          wrap(
            ProjectRow(
              item: item,
              selected: false,
              topOverlap: 0,
              bottomOverlap: 0,
              onHoverChanged: (_) {},
              onTap: () {},
            ),
          ),
        );
        await tester.pump();

        final marker = find.byKey(
          ValueKey('project-row-out-of-date-${item.project.meta.id}'),
        );
        expect(marker, stale ? findsOneWidget : findsNothing);
        final meta = find.textContaining('Out of date', findRichText: true);
        expect(meta, stale ? findsOneWidget : findsNothing);
        if (stale) {
          // First on the line, so a narrow row truncates the progress, not
          // the warning.
          final text = tester.widget<RichText>(meta).text.toPlainText();
          expect(
            text,
            startsWith('${String.fromCharCode(0xFFFC)} Out of date · '),
          );
        }
      }
    });

    testWidgets('shows a long one-liner in full', (tester) async {
      const oneLiner =
          'Implementation is done, the review comments are answered, the '
          'migration ran on every device and the release notes are written; '
          'next comes the release itself, then a week of watching the sync '
          'queue before the old code path can go and the project can close';
      final item = makeTestProjectListItemData(oneLiner: oneLiner);

      await tester.pumpWidget(
        wrap(
          ProjectRow(
            item: item,
            selected: false,
            topOverlap: 0,
            bottomOverlap: 0,
            onHoverChanged: (_) {},
            onTap: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text(oneLiner), findsOneWidget);
      expect(find.text('Test Project'), findsOneWidget);
      expect(tester.widget<Text>(find.text('Test Project')).maxLines, 2);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text(oneLiner),
          matching: find.byType(RichText),
        ),
      );
      expect(paragraph.size.height, greaterThan(2 * 16));
      expect(paragraph.didExceedMaxLines, isFalse);
    });

    group('inference profile pill', () {
      Future<void> pumpRow(
        WidgetTester tester,
        ProjectListItemData item, {
        required bool showInferenceProfile,
      }) async {
        await tester.pumpWidget(
          wrap(
            ProjectRow(
              item: item,
              showInferenceProfile: showInferenceProfile,
              selected: false,
              topOverlap: 0,
              bottomOverlap: 0,
              onHoverChanged: (_) {},
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
      }

      Finder pillFor(ProjectListItemData item) =>
          find.byKey(ValueKey('project-row-profile-${item.project.meta.id}'));

      testWidgets('names the assigned profile when the switch is on', (
        tester,
      ) async {
        final item = makeTestProjectListItemData(
          hasProjectAgent: true,
          inferenceProfileName: 'Claude Sonnet',
        );

        await pumpRow(tester, item, showInferenceProfile: true);

        final pill = tester.widget<DsPill>(
          find.descendant(of: pillFor(item), matching: find.byType(DsPill)),
        );
        expect(pill.label, 'Claude Sonnet');
        expect(pill.variant, DsPillVariant.filled);
        expect(pill.shape, DsPillShape.tag);
        expect(
          find.descendant(
            of: pillFor(item),
            matching: find.byIcon(LottiIcons.aiModel),
          ),
          findsOneWidget,
        );
      });

      testWidgets('marks an agent without a profile with a muted placeholder', (
        tester,
      ) async {
        final item = makeTestProjectListItemData(hasProjectAgent: true);

        await pumpRow(tester, item, showInferenceProfile: true);

        final pill = tester.widget<DsPill>(
          find.descendant(of: pillFor(item), matching: find.byType(DsPill)),
        );
        expect(pill.label, 'No inference profile');
        expect(pill.variant, DsPillVariant.muted);
      });

      testWidgets('warns about an assigned profile that no longer exists', (
        tester,
      ) async {
        final item = makeTestProjectListItemData(
          hasProjectAgent: true,
          inferenceProfileMissing: true,
        );

        await pumpRow(tester, item, showInferenceProfile: true);

        final tokens = tester.element(pillFor(item)).designTokens;
        final pill = tester.widget<DsPill>(
          find.descendant(of: pillFor(item), matching: find.byType(DsPill)),
        );
        expect(pill.label, 'Inference profile missing');
        expect(pill.variant, DsPillVariant.tinted);
        expect(pill.color, tokens.colors.alert.warning.defaultColor);
        expect(
          find.descendant(
            of: pillFor(item),
            matching: find.byIcon(LottiIcons.warning),
          ),
          findsOneWidget,
        );
        expect(find.text('No inference profile'), findsNothing);
      });

      testWidgets('stays hidden while the switch is off', (tester) async {
        final item = makeTestProjectListItemData(
          hasProjectAgent: true,
          inferenceProfileName: 'Claude Sonnet',
        );

        await pumpRow(tester, item, showInferenceProfile: false);

        expect(pillFor(item), findsNothing);
        expect(find.text('Claude Sonnet'), findsNothing);
      });

      testWidgets('stays hidden until the profile has been looked up', (
        tester,
      ) async {
        final item = makeTestProjectListItemData(
          hasProjectAgent: true,
          inferenceProfileLoaded: false,
        );

        await pumpRow(tester, item, showInferenceProfile: true);

        expect(pillFor(item), findsNothing);
        expect(find.text('No inference profile'), findsNothing);
      });

      testWidgets('is absent for a project without an agent', (tester) async {
        final item = makeTestProjectListItemData();

        await pumpRow(tester, item, showInferenceProfile: true);

        expect(pillFor(item), findsNothing);
        expect(find.text('No inference profile'), findsNothing);
      });
    });

    testWidgets('labels an empty project without a warning-colored 0% ring', (
      tester,
    ) async {
      final item = makeTestProjectListItemData(
        totalTaskCount: 0,
        completedTaskCount: 0,
      );

      await tester.pumpWidget(
        wrap(
          ProjectRow(
            item: item,
            selected: false,
            topOverlap: 0,
            bottomOverlap: 0,
            onHoverChanged: (_) {},
            onTap: () {},
          ),
        ),
      );

      expect(
        find.text('No tasks · Ongoing', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('0%'), findsNothing);
      expect(
        find.byKey(
          ValueKey('project-row-progress-ring-${item.project.meta.id}'),
        ),
        findsNothing,
      );
    });

    for (final (tasks, timeSpent, label) in [
      (5, const Duration(hours: 31, minutes: 15), '31h 15m tracked'),
      (5, Duration.zero, '0h 0m tracked'),
      (0, Duration.zero, null),
    ]) {
      testWidgets('$tasks tasks and $timeSpent tracked shows $label', (
        tester,
      ) async {
        final item = makeTestProjectListItemData();
        await tester.pumpWidget(
          wrap(
            ProjectRow(
              item: ProjectListItemData(
                project: item.project,
                category: item.category,
                taskRollup: ProjectTaskRollupData(
                  totalTaskCount: tasks,
                  timeSpent: timeSpent,
                ),
              ),
              selected: false,
              topOverlap: 0,
              bottomOverlap: 0,
              onHoverChanged: (_) {},
              onTap: () {},
            ),
          ),
        );
        await tester.pump();

        final tracked = find.textContaining('tracked');
        expect(
          tester.widgetList<Text>(tracked).map((text) => text.data),
          [?label],
        );
      });
    }

    testWidgets('hides one-liner when null', (tester) async {
      final item = makeTestProjectListItemData();

      await tester.pumpWidget(
        wrap(
          ProjectRow(
            item: item,
            selected: false,
            topOverlap: 0,
            bottomOverlap: 0,
            onHoverChanged: (_) {},
            onTap: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Test Project'), findsOneWidget);
      // Only title and metadata — no extra Text widget for one-liner.
      final textWidgets = tester.widgetList<Text>(find.byType(Text)).toList();
      final oneLinerTexts = textWidgets.where(
        (t) => t.style?.fontSize == 12 && !(t.data ?? '').endsWith('tracked'),
      );
      expect(oneLinerTexts, isEmpty);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      final item = makeTestProjectListItemData();

      await tester.pumpWidget(
        wrap(
          ProjectRow(
            item: item,
            selected: false,
            topOverlap: 0,
            bottomOverlap: 0,
            onHoverChanged: (_) {},
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Test Project'));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });
}
