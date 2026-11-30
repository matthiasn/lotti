import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/widgets/ai_card_chrome.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_button.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/scrollbars/design_system_scrollbar.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/projects/state/project_health_metrics.dart';
import 'package:lotti/features/projects/ui/model/project_list_detail_models.dart';
import 'package:lotti/features/projects/ui/model/project_task_list_options.dart';
import 'package:lotti/features/projects/ui/widgets/project_agent_summary_card.dart';
import 'package:lotti/features/projects/ui/widgets/project_header_title_row.dart';
import 'package:lotti/features/projects/ui/widgets/project_mobile_detail_content.dart';
import 'package:lotti/features/projects/ui/widgets/project_task_list_options_sheet.dart';
import 'package:lotti/features/projects/ui/widgets/project_tasks_panel.dart';
import 'package:lotti/features/projects/ui/widgets/project_timeline_section.dart';
import 'package:lotti/features/projects/ui/widgets/shared_widgets.dart';
import 'package:lotti/features/tasks/ui/header/desktop_task_header.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart';
import 'package:lotti/widgets/tags/meta_tag.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';
import '../../test_utils.dart';

void main() {
  Widget wrap(
    Widget child, {
    Size size = const Size(430, 900),
    ValueNotifier<bool>? listPaneVisible,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    final content = listPaneVisible == null
        ? child
        : ValueListenableBuilder<bool>(
            valueListenable: listPaneVisible,
            builder: (context, visible, _) => ListDetailFocusTraversal(
              debugLabel: 'project-detail-test',
              listPaneVisible: visible,
              canHideListPane: true,
              onListPaneVisibilityChanged: (nextVisible) {
                listPaneVisible.value = nextVisible;
              },
              listPane: const SizedBox(width: 300, child: Text('Project list')),
              divider: const SizedBox(width: 3),
              detailPane: child,
            ),
          );

    return makeTestableWidget2(
      ProviderScope(
        overrides: withServiceOverrides([
          queryChatEnabledProvider.overrideWithValue(false),
        ]),
        child: Theme(
          data: DesignSystemTheme.dark(),
          child: Scaffold(body: content),
        ),
      ),
      mediaQueryData: MediaQueryData(
        size: size,
        padding: const EdgeInsets.only(top: 20),
        textScaler: textScaler,
      ),
    );
  }

  group('ProjectMobileDetailContent', () {
    testWidgets(
      'opens the project plaza and disables the action during saves',
      (
        tester,
      ) async {
        var requests = 0;
        Widget content({bool saving = false}) => wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28),
            onOpenPlaza: () => requests++,
            isSaving: saving,
          ),
          size: const Size(800, 900),
        );
        await tester.pumpWidget(content());
        await tester.tap(find.text('Explore project'));
        expect(requests, 1);
        await tester.pumpWidget(content(saving: true));
        final button = tester.widget<DesignSystemButton>(
          find.ancestor(
            of: find.text('Explore project'),
            matching: find.byType(DesignSystemButton),
          ),
        );
        expect(button.onPressed, isNull);
        await tester.tap(find.text('Explore project'));
        expect(requests, 1);
      },
    );

    testWidgets('composes project work with one unified agent surface', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            agentActionsBuilder: ({required enabled, required focusTask}) =>
                const Text('Agent decisions'),
          ),
          size: const Size(430, 1400),
        ),
      );
      await tester.pump();

      expect(find.byType(ProjectTasksSliverPanel), findsOneWidget);
      final card = tester.widget<ProjectAgentSummaryCard>(
        find.byType(ProjectAgentSummaryCard),
      );
      expect(card.actions, isA<Text>());
      expect(find.byType(AgentSummaryCardSurface), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(ProjectAgentSummaryCard)).dy,
        lessThan(tester.getTopLeft(find.text('Project Tasks')).dy),
      );
    });

    testWidgets('closes with the timeline of what is linked straight to the '
        'project', (tester) async {
      final record = makeTestProjectRecord();
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28),
          ),
        ),
      );
      await tester.pump();

      // Last on the page, so built below the fold.
      final section = tester.widget<ProjectTimelineSection>(
        find.byType(ProjectTimelineSection, skipOffstage: false),
      );
      expect(section.project, same(record.project));
    });

    testWidgets('uses a real overflow menu and forwards project actions', (
      tester,
    ) async {
      var editRequests = 0;
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onEdit: () => editRequests++,
            onArchive: () {},
            onDelete: () {},
          ),
          size: const Size(430, 1400),
        ),
      );

      final menu = tester.widget<DesignSystemContextMenuButton>(
        find.byType(DesignSystemContextMenuButton),
      );
      expect(menu.items.map((item) => item.label), [
        'Edit project',
        'Archive',
        'Delete',
      ]);
      menu.items.first.onTap!();
      expect(editRequests, 1);
    });

    testWidgets('keeps project metadata close to the title with a menu', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onEdit: () {},
          ),
          size: const Size(430, 1400),
        ),
      );
      await tester.pump();

      final titleTop = tester.getTopLeft(find.text('Test Project')).dy;
      final statusTop = tester.getTopLeft(find.text('Open')).dy;
      expect(
        statusTop - titleTop,
        lessThan(48),
        reason: 'The menu hit target must not create an empty toolbar row.',
      );
    });

    group('Explore project', () {
      testWidgets('sits in the title row, at the trailing edge', (
        tester,
      ) async {
        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: makeTestProjectRecord(),
              currentTime: DateTime(2026, 3, 28, 1, 18),
              onOpenPlaza: () {},
              onEdit: () {},
            ),
            size: const Size(1200, 900),
          ),
        );
        await tester.pump();

        final explore = tester.getRect(
          find.widgetWithText(DesignSystemButton, 'Explore project'),
        );
        final title = tester.getRect(find.text('Test Project'));
        final menu = tester.getRect(find.byType(DesignSystemContextMenuButton));

        expect(
          explore.center.dy,
          closeTo(title.center.dy, title.height),
          reason: 'it shares the title row rather than a band beneath it',
        );
        expect(
          explore.left,
          greaterThan(title.right),
          reason: 'it sits after the title, not under it',
        );
        expect(
          explore.right,
          lessThanOrEqualTo(menu.left),
          reason: 'the overflow menu stays the outermost control',
        );
      });

      testWidgets('drops its label on a narrow pane', (tester) async {
        // The surface itself, not just the MediaQuery: the header decides
        // from the width it is actually laid out in.
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: makeTestProjectRecord(),
              currentTime: DateTime(2026, 3, 28, 1, 18),
              onOpenPlaza: () {},
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Explore project'), findsNothing);
        expect(
          find.byIcon(LottiIcons.map),
          findsOneWidget,
          reason: 'the glyph carries the action when the label will not fit',
        );
      });

      testWidgets('drops its label at large text on a wide pane', (
        tester,
      ) async {
        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: makeTestProjectRecord(),
              currentTime: DateTime(2026, 3, 28, 1, 18),
              onOpenPlaza: () {},
            ),
            size: const Size(1200, 900),
            textScaler: const TextScaler.linear(
              ProjectMobileDetailContent.largeTextScale,
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Explore project'), findsNothing);
        expect(find.byIcon(LottiIcons.map), findsOneWidget);
      });

      testWidgets('is absent when the host offers no plaza', (tester) async {
        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: makeTestProjectRecord(),
              currentTime: DateTime(2026, 3, 28, 1, 18),
            ),
            size: const Size(1200, 900),
          ),
        );
        await tester.pump();

        expect(find.text('Explore project'), findsNothing);
        expect(find.byIcon(LottiIcons.map), findsNothing);
      });

      testWidgets('no metadata pill sits under the action rail', (
        tester,
      ) async {
        // A single-line title leaves the header shorter than the 48 pt rail,
        // so the rail hangs into the band the status pills occupy. The pills
        // are laid out after the header, so a pill that reached under the
        // rail would win the pointer — the rail's own hit-test override only
        // claims what nothing later covers. They are left-aligned and the
        // rail is right-aligned, and this pins that they stay apart.
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: makeTestProjectRecord(
                project: makeTestProject(title: 'Ab'),
              ),
              currentTime: DateTime(2026, 3, 28, 1, 18),
              onOpenPlaza: () {},
              onEdit: () {},
              onStatusTap: () {},
              onTargetDateTap: () {},
              onCategoryTap: () {},
            ),
          ),
        );
        await tester.pump();

        // On a phone the overflow menu lives in the top bar, so the title
        // row's rail is the Explore project action alone.
        final rail = tester.getRect(find.byType(DesignSystemIconAction));
        final header = tester.getRect(find.byType(ProjectHeaderTitleRow));
        expect(
          rail.bottom,
          greaterThan(header.bottom),
          reason: 'the fixture must overhang, or this pins nothing',
        );

        for (final pill in tester.widgetList<DsPill>(find.byType(DsPill))) {
          final rect = tester.getRect(find.byWidget(pill));
          expect(
            rect.overlaps(rail),
            isFalse,
            reason: '"${pill.label}" reaches under the action rail',
          );
        }
      });

      testWidgets('keeps the metadata close to the title', (tester) async {
        // The same guard the lone overflow menu has: adding a control to the
        // title row must not open an empty band above the status pills.
        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: makeTestProjectRecord(),
              currentTime: DateTime(2026, 3, 28, 1, 18),
              onOpenPlaza: () {},
              onEdit: () {},
            ),
            size: const Size(1200, 900),
          ),
        );
        await tester.pump();

        expect(
          tester.getTopLeft(find.text('Open')).dy -
              tester.getTopLeft(find.text('Test Project')).dy,
          lessThan(48),
        );
      });
    });

    testWidgets('hides the overflow menu while an inline save runs', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onEdit: () {},
            onArchive: () {},
            onDelete: () {},
            isSaving: true,
          ),
          size: const Size(430, 1400),
        ),
      );

      expect(find.byType(DesignSystemContextMenuButton), findsNothing);
    });

    testWidgets('disables Add task while an inline save runs', (tester) async {
      var addRequests = 0;
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onAddTask: () async => addRequests++,
            isSaving: true,
          ),
          size: const Size(800, 1200),
        ),
      );
      await tester.pump();
      final addButton = find.widgetWithText(DesignSystemButton, 'Add task');
      await tester.ensureVisible(addButton);

      expect(
        tester.widget<DesignSystemButton>(addButton).onPressed,
        isNull,
      );
      await tester.tap(addButton, warnIfMissed: false);
      await tester.pump();
      expect(addRequests, 0);
    });

    testWidgets('forwards the task list options and their control', (
      tester,
    ) async {
      const options = ProjectTaskListOptions(
        groupBy: ProjectTaskGroupBy.status,
      );
      ProjectTaskListOptions? changed;
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            taskListOptions: options,
            onTaskListOptionsChanged: (value) => changed = value,
          ),
          size: const Size(430, 1200),
        ),
      );
      await tester.pump();

      await tester.tap(findMaterialTooltip('Sort and group'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectTaskListOptionsSheetContent), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('project-tasks-group-none')));
      await tester.pump();
      expect(changed, options.copyWith(groupBy: ProjectTaskGroupBy.none));

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
          size: const Size(430, 1200),
        ),
      );
      await tester.pump();
      expect(findMaterialTooltip('Sort and group'), findsNothing);
    });

    testWidgets('an agent band can light up a task in the list', (
      tester,
    ) async {
      final record = makeTestProjectRecord(
        highlightedTaskSummaries: [
          makeTestTaskSummary(
            task: makeTestTask(id: 'lit', title: 'Refill the krill'),
          ),
        ],
      );
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28, 1, 18),
            agentActionsBuilder: ({required enabled, required focusTask}) =>
                TextButton(
                  onPressed: () => focusTask('lit', scroll: false),
                  child: const Text('Mark it'),
                ),
          ),
          size: const Size(430, 1400),
        ),
      );
      await tester.pump();
      final wash = find.byKey(
        const ValueKey('task-summary-row-background-lit'),
      );
      expect(wash, findsNothing);

      await tester.tap(find.text('Mark it'));
      await tester.pump();
      expect(wash, findsOneWidget);
    });

    testWidgets(
      'keeps agent actions mounted but disabled while a mutation runs',
      (
        tester,
      ) async {
        Widget subject({required bool isSaving}) => ProjectMobileDetailContent(
          record: makeTestProjectRecord(),
          currentTime: DateTime(2026, 3, 28, 1, 18),
          agentActionsBuilder: ({required enabled, required focusTask}) =>
              Text(enabled ? 'Agent decisions' : 'Agent decisions (disabled)'),
          isSaving: isSaving,
        );

        await tester.pumpWidget(
          wrap(subject(isSaving: true), size: const Size(430, 1200)),
        );
        await tester.pump();

        expect(find.text('Agent decisions (disabled)'), findsOneWidget);
        expect(find.text('Agent decisions'), findsNothing);

        await tester.pumpWidget(
          wrap(subject(isSaving: false), size: const Size(430, 1200)),
        );
        await tester.pump();

        expect(find.text('Agent decisions'), findsOneWidget);
      },
    );

    testWidgets('rejects a stale Add task callback after saving starts', (
      tester,
    ) async {
      var addRequests = 0;
      const contentKey = ValueKey('project-detail');
      Widget content({required bool isSaving}) => ProjectMobileDetailContent(
        key: contentKey,
        record: makeTestProjectRecord(),
        currentTime: DateTime(2026, 3, 28, 1, 18),
        onAddTask: () async => addRequests++,
        isSaving: isSaving,
      );

      await tester.pumpWidget(
        wrap(content(isSaving: false), size: const Size(800, 1200)),
      );
      await tester.pump();
      final addButton = find.widgetWithText(DesignSystemButton, 'Add task');
      await tester.ensureVisible(addButton);
      final staleCallback = tester
          .widget<DesignSystemButton>(addButton)
          .onPressed!;

      await tester.pumpWidget(
        wrap(content(isSaving: true), size: const Size(800, 1200)),
      );
      staleCallback();
      await tester.pump();

      expect(addRequests, 0);
    });

    testWidgets('uses the task AI card for an empty assessment', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
          size: const Size(430, 1400),
        ),
      );

      expect(find.byType(AgentSummaryCardSurface), findsOneWidget);
      expect(find.byType(TldrHeader), findsOneWidget);
      expect(find.text('No health assessment yet'), findsOneWidget);
    });

    testWidgets('serializes assignment from the unprovisioned health state', (
      tester,
    ) async {
      final assignment = Completer<void>();
      var assignmentRequests = 0;
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            hasProjectAgent: false,
            onAssignAgent: () {
              assignmentRequests++;
              return assignment.future;
            },
          ),
          size: const Size(430, 1400),
        ),
      );

      final assignRow = find.widgetWithText(
        DesignSystemListItem,
        'Assign an agent',
      );
      await tester.tap(assignRow);
      await tester.pump();
      await tester.tap(assignRow);

      expect(assignmentRequests, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      assignment.complete();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('reuses the tappable task breadcrumb at 200% text scale', (
      tester,
    ) async {
      var categoryTaps = 0;
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onCategoryTap: () => categoryTaps++,
            onStatusTap: () {},
          ),
          size: const Size(320, 900),
          textScaler: const TextScaler.linear(2),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Test Project'), findsOneWidget);
      expect(find.byType(TaskHierarchyCrumb), findsOneWidget);
      await tester.tap(find.text('Work'));
      expect(categoryTaps, 1);
    });
    testWidgets('shows an honest empty health state without agent metrics', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
          size: const Size(430, 1400),
        ),
      );
      await tester.pump();

      expect(find.byType(AgentSummaryCardSurface), findsOneWidget);
      expect(find.text('No health assessment yet'), findsOneWidget);
      expect(find.text('Health Score'), findsNothing);
    });

    testWidgets('explains missing health when no project agent exists', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            hasProjectAgent: false,
          ),
          size: const Size(430, 1400),
        ),
      );
      await tester.pump();

      expect(
        find.text(
          'No project agent has been provisioned for this project yet.',
        ),
        findsOneWidget,
      );
      expect(find.byType(AgentSummaryCardSurface), findsNothing);
    });

    testWidgets('renders the user-authored project description', (
      tester,
    ) async {
      final project = makeTestProject().copyWith(
        entryText: const EntryText(
          plainText:
              'Keep the habitat launch work aligned with Mission Control.',
        ),
      );

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(project: project),
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Description'), findsOneWidget);
      expect(
        find.text(
          'Keep the habitat launch work aligned with Mission Control.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('prevents duplicate Add task requests while one is pending', (
      tester,
    ) async {
      final pending = Completer<void>();
      var addRequests = 0;
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onAddTask: () {
              addRequests++;
              return pending.future;
            },
          ),
          size: const Size(800, 1200),
        ),
      );
      await tester.pump();
      final addButton = find.widgetWithText(DesignSystemButton, 'Add task');
      await tester.ensureVisible(addButton);

      await tester.tap(addButton);
      await tester.pump();
      await tester.tap(addButton, warnIfMissed: false);
      await tester.pump();

      expect(addRequests, 1);
      expect(
        tester.widget<DesignSystemButton>(addButton).isLoading,
        isTrue,
      );

      pending.complete();
      await tester.pump();
      expect(
        tester.widget<DesignSystemButton>(addButton).isLoading,
        isFalse,
      );
    });

    testWidgets('disables project actions while Add task is pending', (
      tester,
    ) async {
      final pending = Completer<void>();
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onEdit: () {},
            onArchive: () {},
            onDelete: () {},
            onAddTask: () => pending.future,
            onCategoryTap: () {},
            onTargetDateTap: () {},
            onStatusTap: () {},
          ),
          size: const Size(800, 1200),
        ),
      );
      await tester.pump();
      final addButton = find.widgetWithText(DesignSystemButton, 'Add task');
      await tester.ensureVisible(addButton);

      await tester.tap(addButton);
      await tester.pump();

      expect(find.byType(DesignSystemContextMenuButton), findsNothing);
      expect(
        tester
            .widget<TaskHierarchyCrumb>(find.byType(TaskHierarchyCrumb))
            .onCategoryTap,
        isNull,
      );
      expect(
        tester.widget<ProjectStatusPill>(find.byType(ProjectStatusPill)).onTap,
        isNull,
      );
      expect(
        tester.widget<DsPill>(find.widgetWithText(DsPill, 'Target Date')).onTap,
        isNull,
      );

      pending.complete();
      await tester.pump();
    });

    testWidgets('locks navigation until Add task finishes', (tester) async {
      final pending = Completer<void>();
      var backRequests = 0;
      var openedTasks = 0;
      final record = makeTestProjectRecord(
        highlightedTaskSummaries: [makeTestTaskSummary()],
      );
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onBack: () => backRequests++,
            onTaskTap: (_) => openedTasks++,
            onAddTask: () => pending.future,
          ),
          size: const Size(800, 1200),
        ),
      );
      await tester.pump();
      final addButton = find.widgetWithText(DesignSystemButton, 'Add task');
      await tester.ensureVisible(addButton);

      await tester.tap(addButton);
      await tester.pump();

      expect(
        tester.widget<BackWidget>(find.byType(BackWidget)).enabled,
        isFalse,
      );
      expect(
        tester
            .widget<ProjectTasksSliverPanel>(
              find.byType(ProjectTasksSliverPanel),
            )
            .onTaskTap,
        isNull,
      );
      expect(
        tester.widget<PopScope>(find.byType(PopScope).last).canPop,
        isFalse,
      );
      await tester.tap(find.byType(BackWidget), warnIfMissed: false);
      await tester.tap(
        find.text(record.highlightedTaskSummaries.single.task.data.title),
      );
      expect(backRequests, 0);
      expect(openedTasks, 0);

      pending.complete();
      await tester.pump();

      expect(
        tester.widget<BackWidget>(find.byType(BackWidget)).enabled,
        isTrue,
      );
      expect(
        tester
            .widget<ProjectTasksSliverPanel>(
              find.byType(ProjectTasksSliverPanel),
            )
            .onTaskTap,
        isNotNull,
      );
      expect(
        tester.widget<PopScope>(find.byType(PopScope).last).canPop,
        isTrue,
      );
    });

    testWidgets('disables project actions while deletion is pending', (
      tester,
    ) async {
      final deletion = Completer<void>();
      var addRequests = 0;
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onEdit: () {},
            onArchive: () {},
            onDelete: () => deletion.future,
            onAddTask: () async => addRequests++,
            onCategoryTap: () {},
            onTargetDateTap: () {},
            onStatusTap: () {},
            onRefreshReport: () {},
          ),
          size: const Size(800, 1200),
        ),
      );
      await tester.pump();

      tester
          .widget<DesignSystemContextMenuButton>(
            find.byType(DesignSystemContextMenuButton),
          )
          .items
          .last
          .onTap!();
      await tester.pump();

      expect(find.byType(DesignSystemContextMenuButton), findsNothing);
      expect(
        tester
            .widget<TaskHierarchyCrumb>(find.byType(TaskHierarchyCrumb))
            .onCategoryTap,
        isNull,
      );
      expect(
        tester.widget<ProjectStatusPill>(find.byType(ProjectStatusPill)).onTap,
        isNull,
      );
      expect(
        tester.widget<DsPill>(find.widgetWithText(DsPill, 'Target Date')).onTap,
        isNull,
      );
      final agentCard = tester.widget<ProjectAgentSummaryCard>(
        find.byType(ProjectAgentSummaryCard),
      );
      expect(agentCard.isMutating, isTrue);
      expect(find.text('Agent decisions'), findsNothing);
      final addButton = find.widgetWithText(DesignSystemButton, 'Add task');
      await tester.ensureVisible(addButton);
      expect(tester.widget<DesignSystemButton>(addButton).onPressed, isNull);
      await tester.tap(addButton, warnIfMissed: false);
      expect(addRequests, 0);

      deletion.complete();
      await tester.pump();
    });

    testWidgets('opens the first blocked task from the health action', (
      tester,
    ) async {
      final openTask = makeTestTask(id: 'open-task', title: 'Open task');
      final blockedTask =
          makeTestTask(
            id: 'blocked-task',
            title: 'Blocked task',
          ).copyWith(
            data: makeTestTask().data.copyWith(
              title: 'Blocked task',
              status: TaskStatus.blocked(
                id: 'blocked-status',
                createdAt: DateTime(2026, 3, 20),
                utcOffset: 0,
                reason: 'Waiting for launch clearance',
              ),
            ),
          );
      TaskSummary? opened;
      final record = makeTestProjectRecord(
        healthMetrics: makeTestProjectHealthMetrics(
          band: ProjectHealthBand.blocked,
        ),
        highlightedTaskSummaries: [
          makeTestTaskSummary(task: openTask),
          makeTestTaskSummary(task: blockedTask),
        ],
      );

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onTaskTap: (summary) => opened = summary,
          ),
        ),
      );
      await tester.pump();

      // The brief's blocked chip names the task it opens.
      await tester.tap(find.textContaining('Blocked: '));
      await tester.pump();

      expect(opened?.task.meta.id, 'blocked-task');
    });

    testWidgets('keeps Back on the standalone mobile detail route', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: makeTestProjectRecord(),
              currentTime: DateTime(2026, 3, 28, 1, 18),
            ),
          ),
        );

        expect(find.byType(BackWidget), findsOneWidget);
        // No host callback: the arrow is inert rather than falling back to
        // global navigation.
        expect(
          tester.widget<BackWidget>(find.byType(BackWidget)).enabled,
          isFalse,
        );
        // ...and screen readers hear a disabled button with nothing to do.
        final backLabel = MaterialLocalizations.of(
          tester.element(find.byType(BackWidget)),
        ).backButtonTooltip;
        expect(
          tester.getSemantics(find.bySemanticsLabel(backLabel)),
          matchesSemantics(
            label: backLabel,
            isButton: true,
            hasEnabledState: true,
          ),
        );
        expect(
          tester.getCenter(find.byType(BackWidget)).dx,
          lessThan(
            tester.getCenter(find.byType(ProjectMobileDetailContent)).dx,
          ),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('puts the overflow menu in the top bar, level with Back', (
      tester,
    ) async {
      var backRequests = 0;
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onBack: () => backRequests++,
            onEdit: () {},
          ),
        ),
      );

      final back = tester.getCenter(find.byType(BackWidget));
      final menu = tester.getCenter(find.byType(DesignSystemContextMenuButton));
      final title = tester.getCenter(
        find.text(makeTestProjectRecord().project.data.title),
      );
      // One bar: Back at the leading edge, the menu at the trailing one, both
      // above the title rather than beside it.
      expect(menu.dy, moreOrLessEquals(back.dy, epsilon: 1));
      expect(menu.dx, greaterThan(title.dx));
      expect(menu.dy, lessThan(title.dy));

      await tester.tap(find.byType(BackWidget));
      expect(backRequests, 1);
    });

    testWidgets('keeps a small mobile scrollbar outside the content gutter', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onBack: () {},
          ),
        ),
      );

      final scrollbar = tester.widget<DesignSystemScrollbar>(
        find.byType(DesignSystemScrollbar),
      );
      final scrollbarRect = tester.getRect(find.byType(DesignSystemScrollbar));
      final contentRect = tester.getRect(
        find.byType(ProjectMobileDetailContent),
      );
      expect(scrollbar.size, DesignSystemScrollbarSize.small);
      expect(scrollbarRect.right, contentRect.right);
    });

    testWidgets('omits mobile Back inside the desktop split view', (
      tester,
    ) async {
      final listPaneVisible = ValueNotifier(false);
      addTearDown(listPaneVisible.dispose);

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
          size: const Size(1280, 800),
          listPaneVisible: listPaneVisible,
        ),
      );

      expect(find.byType(BackWidget), findsNothing);
    });

    testWidgets('caps wide desktop detail content at the reading measure', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
          size: const Size(1440, 900),
        ),
      );
      await tester.pump();

      final tokens = tester
          .element(find.byType(ProjectMobileDetailContent))
          .designTokens;
      expect(
        tester.getSize(find.byType(CustomScrollView)).width,
        kDetailContentMaxWidth - tokens.spacing.step5 * 2,
      );
      expect(
        tester.getSize(find.byType(ProjectAgentSummaryCard)).width,
        tester.getSize(find.byType(CustomScrollView)).width,
      );
    });

    testWidgets('lazily builds far task rows as the detail page scrolls', (
      tester,
    ) async {
      final record = makeTestProjectRecord(
        highlightedTaskSummaries: List.generate(
          50,
          (index) => makeTestTaskSummary(
            task: makeTestTask(
              id: 'task-$index',
              title: 'Task $index',
            ),
            oneLiner: 'Summary line $index',
          ),
        ),
      );

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28, 1, 18),
            taskListOptions: const ProjectTaskListOptions(
              groupBy: ProjectTaskGroupBy.none,
              sortBy: ProjectTaskSortBy.title,
            ),
          ),
        ),
      );
      await tester.pump();

      // Title order puts "Task 9" last.
      expect(find.text('Task 0'), findsOneWidget);
      expect(find.text('Task 9'), findsNothing);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -8000));
      await tester.pump();

      expect(find.text('Task 9'), findsOneWidget);
    });

    testWidgets('shows health once inside the AI card before project work', (
      tester,
    ) async {
      final record = makeTestProjectRecord(
        project: makeTestProject(
          id: 'project-1',
          title: 'Design system',
          categoryId: 'cat-1',
          targetDate: DateTime(2026, 3, 26),
          status: ProjectStatus.active(
            id: 'active',
            createdAt: DateTime(2026, 3, 20),
            utcOffset: 0,
          ),
        ),
        healthMetrics: makeTestProjectHealthMetrics(
          band: ProjectHealthBand.atRisk,
          rationale: 'The critical path is slipping behind plan.',
        ),
      );

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Design system'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('At Risk'), findsOneWidget);
      expect(find.byIcon(LottiIcons.expandBoth), findsNothing);

      final titleTop = tester.getTopLeft(find.text('Design system'));
      final statusTop = tester.getTopLeft(find.text('Active'));
      final categoryTop = tester.getTopLeft(find.text('Work'));
      final riskTop = tester.getTopLeft(find.text('At Risk'));
      final tasksTop = tester.getTopLeft(find.text('Project Tasks'));

      expect(statusTop.dy, greaterThan(titleTop.dy));
      expect(categoryTop.dy, lessThan(titleTop.dy));
      expect(riskTop.dy, greaterThan(titleTop.dy));
      expect(riskTop.dy, greaterThan(categoryTop.dy));
      expect(riskTop.dy, lessThan(tasksTop.dy));
      expect(statusTop.dy, greaterThan(titleTop.dy));
    });

    testWidgets('uses the same heading tier as Task Details', (tester) async {
      final record = makeTestProjectRecord(
        project: makeTestProject(
          id: 'project-1',
          title: 'Design system',
          categoryId: 'cat-1',
        ),
      );

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
        ),
      );
      await tester.pump();

      final title = tester.widget<Text>(find.text('Design system'));
      final tokens = tester.element(find.text('Design system')).designTokens;

      expect(
        title.style?.fontSize,
        tokens.typography.styles.heading.heading2.fontSize,
      );
      expect(
        title.style?.fontWeight,
        tokens.typography.styles.heading.heading2.fontWeight,
      );
      expect(title.style?.height, closeTo(1.15, 0.0001));
    });

    testWidgets(
      'moves the status pill to its own right-aligned line when the title is too wide',
      (
        tester,
      ) async {
        final record = makeTestProjectRecord(
          project: makeTestProject(
            id: 'project-1',
            title:
                'A very long project title that should force the active selector onto a new line',
            categoryId: 'cat-1',
            targetDate: DateTime(2026, 3, 26),
            status: ProjectStatus.active(
              id: 'active',
              createdAt: DateTime(2026, 3, 20),
              utcOffset: 0,
            ),
          ),
        );

        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: record,
              currentTime: DateTime(2026, 3, 28, 1, 18),
            ),
            size: const Size(320, 900),
          ),
        );
        await tester.pump();

        final titleTop = tester.getTopLeft(
          find.textContaining('A very long project title'),
        );
        final statusTop = tester.getTopLeft(find.text('Active'));

        expect(statusTop.dy, greaterThan(titleTop.dy));
      },
    );

    testWidgets('uses the same summary body and disclosure as task agents', (
      tester,
    ) async {
      final record = makeTestProjectRecord(
        aiSummary: 'Short project read.',
        reportContent: 'Short project read.\n\nMore detail.',
      );

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AgentSummaryCardSurface), findsOneWidget);
      expect(find.byType(TldrHeader), findsOneWidget);
      expect(find.byType(TldrBody), findsOneWidget);
      expect(find.text('Short project read.'), findsOneWidget);
      expect(find.text('Read more'), findsOneWidget);
    });

    testWidgets('forwards report controls to the unified agent card', (
      tester,
    ) async {
      void refresh() {}

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: makeTestProjectRecord(),
            currentTime: DateTime(2026, 3, 28, 1, 18),
            onRefreshReport: refresh,
            isRefreshingReport: true,
          ),
        ),
      );
      await tester.pump();

      final card = tester.widget<ProjectAgentSummaryCard>(
        find.byType(ProjectAgentSummaryCard),
      );
      expect(card.onRefresh, same(refresh));
      expect(card.isRefreshing, isTrue);
    });

    testWidgets(
      'shows the empty-report placeholder when both the AI summary and the '
      'report content are empty',
      (tester) async {
        // Nothing blocked either: a blocked task would still earn the brief
        // its body, to carry the chip that names it.
        final record = makeTestProjectRecord(
          aiSummary: '',
          reportContent: '',
          blockedTaskCount: 0,
        );

        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: record,
              currentTime: DateTime(2026, 3, 28, 1, 18),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('No health assessment yet'), findsOneWidget);
        expect(find.byType(TldrBody), findsNothing);
      },
    );

    testWidgets('omits report freshness when no report exists', (tester) async {
      final record = makeTestProjectRecord(
        aiSummary: '',
        reportContent: '',
        hasReportTimestamp: false,
      );

      await tester.pumpWidget(
        wrap(
          ProjectMobileDetailContent(
            record: record,
            currentTime: DateTime(2026, 3, 28, 1, 18),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('Updated'), findsNothing);
    });

    testWidgets(
      'renders the tappable category placeholder when the project has no '
      'category but the page wires up onCategoryTap',
      (tester) async {
        var categoryTapCount = 0;
        final record = _makeRecordWithNoCategory();

        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: record,
              currentTime: DateTime(2026, 3, 28, 1, 18),
              onCategoryTap: () => categoryTapCount++,
            ),
          ),
        );
        await tester.pump();

        // No real category crumb is shown; the Task-style muted metadata pill
        // remains the explicit affordance for assigning one.
        expect(find.byType(CategoryTag), findsNothing);
        final placeholder = tester.widget<DsPill>(
          find.widgetWithText(DsPill, 'Category'),
        );
        expect(placeholder.variant, DsPillVariant.muted);

        await tester.tap(find.text('Category'));
        await tester.pump();
        expect(categoryTapCount, 1);
      },
    );

    testWidgets(
      'omits the category placeholder when the project has no category and '
      'onCategoryTap is not wired up',
      (tester) async {
        final record = _makeRecordWithNoCategory();

        await tester.pumpWidget(
          wrap(
            ProjectMobileDetailContent(
              record: record,
              currentTime: DateTime(2026, 3, 28, 1, 18),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(CategoryTag), findsNothing);
        expect(find.text('Category'), findsNothing);
      },
    );
  });
}

/// A record without a category, shared by the category-placeholder tests.
ProjectRecord _makeRecordWithNoCategory() {
  return ProjectRecord(
    project: makeTestProject(
      id: 'project-1',
      title: 'Uncategorised project',
    ),
    category: null,
    healthMetrics: null,
    completedTaskCount: 0,
    totalTaskCount: 0,
    blockedTaskCount: 0,
    aiSummary: 'Test AI summary.',
    reportContent: 'Test AI summary.',
    reportUpdatedAt: DateTime(2026, 4, 2, 7, 30),
    highlightedTaskSummaries: const [],
    highlightedTasksTotalDuration: Duration.zero,
  );
}
