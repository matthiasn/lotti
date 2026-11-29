// ignore_for_file: invalid_use_of_internal_member

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/projects_overview_models.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_floating_action_button.dart';
import 'package:lotti/features/design_system/components/buttons/ds_ai_disc_button.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/components/chips/active_filter_chip.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_button.dart';
import 'package:lotti/features/design_system/components/navigation/desktop_detail_empty_state.dart';
import 'package:lotti/features/design_system/components/navigation/resizable_divider.dart';
import 'package:lotti/features/design_system/state/pane_width_controller.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/ui/app_command_controller.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/plaza/state/project_plaza_provider.dart';
import 'package:lotti/features/plaza/ui/category_plaza_page.dart';
import 'package:lotti/features/projects/state/project_detail_controller.dart';
import 'package:lotti/features/projects/state/project_detail_record_provider.dart';
import 'package:lotti/features/projects/state/project_providers.dart';
import 'package:lotti/features/projects/ui/pages/project_details_page.dart';
import 'package:lotti/features/projects/ui/pages/projects_tab_page.dart';
import 'package:lotti/features/projects/ui/widgets/project_create_modal.dart';
import 'package:lotti/features/projects/ui/widgets/projects_overview_content.dart';
import 'package:lotti/features/recent_searches/domain/recent_search.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../helpers/test_finders.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/ui/evolution/widgets/evolution_recorder_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../../recent_searches/test_utils.dart';
import '../../test_utils.dart';

/// Loading-state detail controller stub for the split-view swap test.
class _StubProjectDetailController extends ProjectDetailController {
  _StubProjectDetailController({this.project}) : super('p1');

  final ProjectEntry? project;

  @override
  ProjectDetailState build() => ProjectDetailState(
    project: project,
    linkedTasks: [],
    isLoading: project == null,
    isSaving: false,
    hasChanges: false,
  );
}

void main() {
  late MockUserActivityService mockUserActivityService;

  ProjectCategoryGroup buildWorkGroup() {
    final category = CategoryTestUtils.createTestCategory(
      id: 'work',
      name: 'Work',
    );

    return ProjectCategoryGroup(
      categoryId: category.id,
      category: category,
      projects: [
        ProjectListItemData(
          project: makeTestProject(
            id: 'project-1',
            title: 'Device Sync',
            status: ProjectStatus.active(
              id: 'status-1',
              createdAt: DateTime(2024, 3, 15),
              utcOffset: 0,
            ),
            categoryId: category.id,
            targetDate: DateTime(2024, 3, 27),
          ),
          category: category,
          taskRollup: const ProjectTaskRollupData(
            totalTaskCount: 5,
            completedTaskCount: 3,
          ),
        ),
        ProjectListItemData(
          project: makeTestProject(
            id: 'project-2',
            title: 'API Migration',
            status: ProjectStatus.completed(
              id: 'status-2',
              createdAt: DateTime(2024, 3, 16),
              utcOffset: 0,
            ),
            categoryId: category.id,
            targetDate: DateTime(2024, 3, 30),
          ),
          category: category,
          taskRollup: const ProjectTaskRollupData(
            totalTaskCount: 3,
            completedTaskCount: 3,
          ),
        ),
      ],
    );
  }

  ProjectCategoryGroup buildStudyGroup() {
    final category = CategoryTestUtils.createTestCategory(
      id: 'study',
      name: 'Study',
    );

    return ProjectCategoryGroup(
      categoryId: category.id,
      category: category,
      projects: [
        ProjectListItemData(
          project: makeTestProject(
            id: 'project-3',
            title: 'React Course',
            categoryId: category.id,
          ),
          category: category,
          taskRollup: const ProjectTaskRollupData(totalTaskCount: 2),
        ),
      ],
    );
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    required List<ProjectCategoryGroup> groups,
    List<ProjectCategoryGroup>? overviewGroups,
    MediaQueryData? mediaQueryData,
    ThemeData? theme,
    bool overrideVisibleGroups = true,
    List<Override> extraOverrides = const [],
  }) async {
    final snapshot = ProjectsOverviewSnapshot(
      groups: overviewGroups ?? groups,
    );
    final overrides = [
      // The project page's timeline and record pill are not this test's
      // subject; neither leaves a timer behind.
      noProjectTimeline,
      quietProjectRecorder,
      projectsOverviewProvider.overrideWith(
        (ref) => Stream.value(snapshot),
      ),
      if (overrideVisibleGroups)
        visibleProjectGroupsProvider.overrideWith(
          (ref) => AsyncValue.data(groups),
        ),
      ...extraOverrides,
    ];

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const AppCommandHost(
          handlers: {},
          platform: TargetPlatform.windows,
          child: ProjectsTabPage(),
        ),
        mediaQueryData: mediaQueryData,
        theme: theme ?? withOverrides(ThemeData.dark(useMaterial3: true)),
        overrides: withServiceOverrides(overrides),
      ),
    );
    await tester.pump();
  }

  setUp(() async {
    mockUserActivityService = MockUserActivityService();
    when(() => mockUserActivityService.updateActivity()).thenReturn(null);

    await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<UserActivityService>(mockUserActivityService);
        final mockNavService = MockNavService();
        when(() => mockNavService.isDesktopMode).thenReturn(false);
        when(
          () => mockNavService.desktopSelectedProjectId,
        ).thenReturn(ValueNotifier<String?>(null));
        // The project page's action bar asks which page is on screen.
        when(() => mockNavService.activeRoute).thenReturn('/projects');
        when(
          () => mockNavService.activeRouteChanges,
        ).thenReturn(ValueNotifier<String>('/projects'));
        getIt.registerSingleton<NavService>(mockNavService);

        // The create modal launched from the FAB resolves its selected
        // category's name through the cache.
        // Default to "no category" so the form builds.
        final mockEntitiesCacheService = MockEntitiesCacheService();
        when(
          () => mockEntitiesCacheService.getCategoryById(any()),
        ).thenReturn(null);
        getIt.registerSingleton<EntitiesCacheService>(
          mockEntitiesCacheService,
        );
      },
    );
  });

  tearDown(() async {
    beamToNamedOverride = null;
    await tearDownTestGetIt();
  });

  testWidgets('category plaza action opens only the chosen category', (
    tester,
  ) async {
    await pumpPage(
      tester,
      groups: [buildWorkGroup(), buildStudyGroup()],
      extraOverrides: [
        categoryPlazaProvider('work').overrideWith((ref) => Stream.value(null)),
      ],
    );
    final label = tester
        .element(find.byType(ProjectsTabPage))
        .messages
        .plazaExploreCategory;
    // The way in is the map glyph in the category header's trailing
    // corner; its tooltip and semantics carry the label.
    await tester.tap(find.byTooltip(label).first);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CategoryPlazaPage>(find.byType(CategoryPlazaPage))
          .categoryId,
      'work',
    );
    expect(find.text('This category has no visible projects.'), findsOneWidget);
    final context = tester.element(find.byType(CategoryPlazaPage));
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(find.byType(CategoryPlazaPage), findsNothing);
    expect(find.text('Device Sync'), findsOneWidget);
  });

  testWidgets('renders grouped projects with an enabled search bar', (
    tester,
  ) async {
    await pumpPage(
      tester,
      groups: [buildWorkGroup(), buildStudyGroup()],
    );

    expect(
      find.text(
        tester
            .element(find.byType(ProjectsTabPage))
            .messages
            .navTabTitleProjects,
      ),
      findsOneWidget,
    );
    expect(find.text('Work'), findsOneWidget);
    expect(
      find.text(
        tester
            .element(find.byType(ProjectsTabPage))
            .messages
            .projectCountSummary(2),
      ),
      findsOneWidget,
    );
    expect(find.text('Device Sync'), findsOneWidget);
    expect(find.text('API Migration'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(findRichTextContaining('5 tasks'), findsOneWidget);
    expect(findRichTextContaining('Due Mar 27'), findsOneWidget);
    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.enabled, isTrue);
  });

  group('the mobile navigation launcher owns the create action', () {
    testWidgets('the projects list drops its floating button so the launcher '
        'can dock the same action on its own row', (tester) async {
      await pumpPage(tester, groups: [buildWorkGroup()]);
      // The Scaffold animates its floating button out, so it outlives the
      // rebuild that dropped it.
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(DesignSystemFloatingActionButton), findsNothing);
      expect(find.byType(DesignSystemBottomNavigationFabPadding), findsNothing);
    });

    testWidgets('a desktop window keeps the floating button, lifted by the '
        'clearance wrapper — the sidebar replaces the launcher there', (
      tester,
    ) async {
      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
        mediaQueryData: desktopLayoutMediaQueryData,
      );

      expect(find.bySemanticsLabel('New Project'), findsOneWidget);
      expect(find.byType(DesignSystemFloatingActionButton), findsOneWidget);
      expect(
        find.byType(DesignSystemBottomNavigationFabPadding),
        findsOneWidget,
      );
    });

    testWidgets(
      'projectsTabDockAction is a glyph action named for the create modal it '
      'opens, and needs nothing from the overview query the floating button '
      'waits for — a chip arriving late would shove Navigate sideways',
      (tester) async {
        // Deliberately no page and no `projectsOverviewProvider`: the factory
        // is a pure function of context, which is what makes the docked
        // action available from the first frame.
        MobileNavDockAction? action;
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            Consumer(
              builder: (context, ref, _) {
                action = projectsTabDockAction(context, ref);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pump();

        // Glyph, not worded: the page is titled Projects and lists projects.
        expect(action, isNotNull);
        expect(action!.worded, isFalse);
        expect(action!.icon, LottiIcons.add);
        expect(
          action!.label,
          tester.element(find.byType(Consumer)).messages.projectCreateButton,
        );

        // ...and it opens the same modal the floating button opens.
        action!.onPressed();
        await tester.pumpAndSettle();
        expect(find.byType(ProjectCreateForm), findsOneWidget);
      },
    );

    double listBottomPadding(WidgetTester tester) => tester
        .widget<ProjectsOverviewContent>(find.byType(ProjectsOverviewContent))
        .listBottomPadding;

    testWidgets(
      "and reserves the launcher's height but not a floating button's "
      'footprint, so the docked chip leaves no empty gutter above it',
      (tester) async {
        await pumpPage(tester, groups: [buildWorkGroup()]);
        await tester.pump(const Duration(milliseconds: 400));

        final context = tester.element(find.byType(ProjectsTabPage));
        final occupied = DesignSystemBottomNavigationBar.occupiedHeight(
          context,
        );
        // The harness renders at a phone width, so the launcher genuinely
        // occupies space — a zero here would make the assertion vacuous.
        expect(occupied, greaterThan(0));
        expect(listBottomPadding(tester), occupied);
      },
    );

    testWidgets(
      "a desktop list reserves its floating button's own footprint above "
      'the sidebar-only clearance',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          mediaQueryData: desktopLayoutMediaQueryData,
        );

        final context = tester.element(find.byType(ProjectsTabPage));
        // Desktop reserves nothing for a bottom bar; the allowance is the
        // button's footprint alone.
        expect(DesignSystemBottomNavigationBar.occupiedHeight(context), 0);
        expect(
          listBottomPadding(tester),
          context.designTokens.spacing.step12,
        );
      },
    );

    testWidgets(
      'the page still withholds its own floating button until the overview '
      'resolves',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          overrideVisibleGroups: false,
          mediaQueryData: desktopLayoutMediaQueryData,
          extraOverrides: [
            visibleProjectGroupsProvider.overrideWith(
              (ref) => const AsyncValue<List<ProjectCategoryGroup>>.loading(),
            ),
          ],
        );
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byType(DesignSystemFloatingActionButton), findsNothing);
      },
    );
  });

  testWidgets(
    'list bottom padding grows with the home-indicator inset',
    (tester) async {
      double paddingFor(WidgetTester t) => t
          .widget<ProjectsOverviewContent>(
            find.byType(ProjectsOverviewContent),
          )
          .listBottomPadding;

      // A phone without a home indicator (no bottom inset).
      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
        mediaQueryData: const MediaQueryData(size: Size(390, 844)),
      );
      final withoutInset = paddingFor(tester);

      // Same page on a home-indicator device: the clearance must track the
      // inset the docked bar absorbs, not sit on a hardcoded constant.
      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
        mediaQueryData: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(bottom: 34),
        ),
      );
      expect(paddingFor(tester), greaterThan(withoutInset));
    },
  );

  testWidgets('renders the grouped projects page in light theme', (
    tester,
  ) async {
    await pumpPage(
      tester,
      groups: [buildWorkGroup(), buildStudyGroup()],
      theme: withOverrides(ThemeData.light(useMaterial3: true)),
    );

    expect(tester.takeException(), isNull);
    expect(
      find.text(
        tester
            .element(find.byType(ProjectsTabPage))
            .messages
            .navTabTitleProjects,
      ),
      findsOneWidget,
    );
    expect(find.text('Work'), findsOneWidget);
    expect(
      find.text(
        tester
            .element(find.byType(ProjectsTabPage))
            .messages
            .projectCountSummary(2),
      ),
      findsOneWidget,
    );
    expect(find.text('Device Sync'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('switches Current/All scope and exposes the sort choices', (
    tester,
  ) async {
    await pumpPage(tester, groups: [buildWorkGroup()]);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProjectsTabPage)),
    );

    expect(find.text('Current'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    await tester.tap(find.text('All'));
    expect(
      container.read(projectsFilterControllerProvider).selectedStatusIds,
      isEmpty,
    );
    await tester.tap(find.text('Current'));
    expect(
      container.read(projectsFilterControllerProvider).selectedStatusIds,
      currentProjectStatusFilterIds,
    );

    final sortMenu = tester.widget<DesignSystemContextMenuButton>(
      find.byType(DesignSystemContextMenuButton),
    );
    expect(sortMenu.icon, LottiIcons.sort);
    expect(find.byIcon(LottiIcons.filter), findsOneWidget);
    expect(
      sortMenu.items.map((item) => item.label),
      ['Needs attention', 'Target date', 'Recently updated', 'Name'],
    );
    sortMenu.items[2].onTap!();
    expect(
      container.read(projectsFilterControllerProvider).sortMode,
      ProjectsSortMode.recent,
    );
  });

  testWidgets('row tap opens the top-level project detail route', (
    tester,
  ) async {
    var navigatedPath = '';
    beamToNamedOverride = (path) => navigatedPath = path;

    await pumpPage(
      tester,
      groups: [buildWorkGroup()],
    );

    await tester.tap(find.text('Device Sync'));
    await tester.pump();

    expect(
      navigatedPath,
      '/projects/project-1',
    );
  });

  testWidgets('create button opens the responsive create modal', (
    tester,
  ) async {
    // Guard against a regression to the old full-screen route: the FAB must
    // open the modal in-place, not beam away.
    var beamed = false;
    beamToNamedOverride = (_) => beamed = true;

    // Desktop-wide: on a phone the launcher docks the create action instead.
    await pumpPage(
      tester,
      groups: [buildWorkGroup()],
      mediaQueryData: desktopLayoutMediaQueryData,
    );

    final messages = tester.element(find.byType(ProjectsTabPage)).messages;

    await tester.tap(find.bySemanticsLabel('New Project'));
    await tester.pumpAndSettle();

    expect(beamed, isFalse);
    // The modal renders the create form: its title bar, the title field
    // label, and the action buttons.
    expect(find.text(messages.projectCreateTitle), findsWidgets);
    expect(find.byType(ProjectCreateForm), findsOneWidget);
    expect(find.text(messages.cancelButton), findsOneWidget);
    expect(find.text(messages.createButton), findsOneWidget);
  });

  testWidgets('a saved project opens; a dismissed modal stays on the list', (
    tester,
  ) async {
    final beamed = <String>[];
    beamToNamedOverride = beamed.add;

    await pumpPage(
      tester,
      groups: [buildWorkGroup()],
      mediaQueryData: desktopLayoutMediaQueryData,
    );

    await tester.tap(find.bySemanticsLabel('New Project'));
    await tester.pumpAndSettle();
    final messages = tester.element(find.byType(ProjectCreateForm)).messages;
    await tester.tap(find.text(messages.cancelButton));
    await tester.pumpAndSettle();
    expect(beamed, isEmpty);

    await tester.tap(find.bySemanticsLabel('New Project'));
    await tester.pumpAndSettle();
    // The form pops its route with the created project on a successful save
    // (covered in project_create_modal_test.dart).
    Navigator.of(
      tester.element(find.byType(ProjectCreateForm)),
    ).pop(makeTestProject(id: 'new-project'));
    await tester.pumpAndSettle();

    expect(beamed, ['/projects/new-project']);
  });

  testWidgets('commands focus search and open the create modal', (
    tester,
  ) async {
    await pumpPage(tester, groups: [buildWorkGroup()]);
    final commandContext = tester.element(find.byType(Scaffold).first);
    final commandController = AppCommandControllerProvider.of(commandContext);

    expect(
      await commandController.invoke(commandContext, AppCommandId.focusSearch),
      isTrue,
    );
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
      isTrue,
    );

    final createInvocation = commandController.invoke(
      commandContext,
      AppCommandId.createInContext,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ProjectCreateForm), findsOneWidget);

    final messages = tester.element(find.byType(ProjectCreateForm)).messages;
    await tester.tap(find.text(messages.cancelButton));
    await tester.pump();
    expect(await createInvocation, isTrue);
  });

  testWidgets('opens the shared filter modal from the header icon', (
    tester,
  ) async {
    await pumpPage(
      tester,
      groups: [buildWorkGroup(), buildStudyGroup()],
    );

    await tester.tap(find.byIcon(LottiIcons.filter));
    await tester.pumpAndSettle();

    expect(find.text('Filter projects'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
  });

  testWidgets(
    'filter modal reads the latest controller state when it opens',
    (tester) async {
      await pumpPage(
        tester,
        groups: [buildWorkGroup(), buildStudyGroup()],
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProjectsTabPage)),
      );
      container
          .read(projectsFilterControllerProvider.notifier)
          .filter = const ProjectsFilter(
        selectedStatusIds: {ProjectStatusFilterIds.active},
        selectedCategoryIds: {'work'},
        textQuery: 'invocation-time query',
        searchMode: ProjectsSearchMode.localText,
      );

      // Deliberately open the modal before another page frame is pumped. This
      // proves the callback reads the notifier at invocation time instead of
      // using the filter captured by the previous build.
      await tester.tap(find.byIcon(LottiIcons.filter));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Status, Active'), findsOneWidget);
      expect(find.bySemanticsLabel('Category, Work'), findsOneWidget);

      final applyButton = find.byKey(
        const ValueKey('design-system-task-filter-apply'),
      );
      await tester.ensureVisible(applyButton);
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      final applied = container.read(projectsFilterControllerProvider);
      expect(applied.selectedStatusIds, {ProjectStatusFilterIds.active});
      expect(applied.selectedCategoryIds, {'work'});
      expect(applied.textQuery, 'invocation-time query');
      expect(applied.searchMode, ProjectsSearchMode.localText);
    },
  );

  testWidgets(
    "the filter sheet switch shows each project agent's inference profile",
    (tester) async {
      final work = buildWorkGroup();
      final profiled = work.copyWith(
        projects: [
          work.projects.first.withAgentSidecar(
            oneLiner: null,
            hasProjectAgent: true,
            inferenceProfileName: 'Claude Sonnet',
            inferenceProfileMissing: false,
            inferenceProfileLoaded: true,
            reportStale: false,
          ),
          work.projects.last.withAgentSidecar(
            oneLiner: null,
            hasProjectAgent: true,
            inferenceProfileName: null,
            inferenceProfileMissing: false,
            inferenceProfileLoaded: true,
            reportStale: false,
          ),
        ],
      );
      await pumpPage(tester, groups: [profiled, buildStudyGroup()]);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProjectsTabPage)),
      );

      // Off by default: no pills.
      expect(find.text('Claude Sonnet'), findsNothing);
      expect(find.text('No inference profile'), findsNothing);

      await tester.tap(find.byIcon(LottiIcons.filter));
      await tester.pumpAndSettle();
      final toggle = find.byKey(
        const ValueKey(
          'design-system-task-filter-toggle-show-inference-profile',
        ),
      );
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pump();
      final applyButton = find.byKey(
        const ValueKey('design-system-task-filter-apply'),
      );
      await tester.ensureVisible(applyButton);
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      expect(
        container.read(projectsFilterControllerProvider).showInferenceProfile,
        isTrue,
      );
      expect(
        tester
            .widget<ProjectsOverviewContent>(
              find.byType(ProjectsOverviewContent),
            )
            .showInferenceProfile,
        isTrue,
      );
      expect(find.text('Claude Sonnet'), findsOneWidget);
      expect(find.text('No inference profile'), findsOneWidget);
    },
  );

  testWidgets('preserves category filters while overview metadata reloads', (
    tester,
  ) async {
    final groups = [buildWorkGroup(), buildStudyGroup()];
    final snapshot = ProjectsOverviewSnapshot(groups: groups);
    final reloading = const AsyncLoading<ProjectsOverviewSnapshot>()
        .copyWithPrevious(
          AsyncData(snapshot),
          isRefresh: false,
        );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const ProjectsTabPage(),
        theme: withOverrides(ThemeData.dark(useMaterial3: true)),
        overrides: [
          projectsOverviewProvider.overrideWithValue(reloading),
          visibleProjectGroupsProvider.overrideWith(
            (ref) => AsyncValue.data(groups),
          ),
        ],
      ),
    );
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProjectsTabPage)),
    );
    container
        .read(projectsFilterControllerProvider.notifier)
        .setSelectedCategoryIds({'work'});
    await tester.pump();
    expect(container.read(projectsOverviewProvider).isLoading, isTrue);
    expect(container.read(projectsOverviewProvider).value, isNotNull);

    await tester.tap(find.byIcon(LottiIcons.filter));
    await tester.pumpAndSettle();
    final applyButton = find.byKey(
      const ValueKey('design-system-task-filter-apply'),
    );
    await tester.ensureVisible(applyButton);
    await tester.tap(applyButton);
    await tester.pumpAndSettle();

    expect(
      container.read(projectsFilterControllerProvider).selectedCategoryIds,
      {'work'},
    );
  });

  testWidgets('opens the shared DS status picker from the filter sheet', (
    tester,
  ) async {
    await pumpPage(
      tester,
      groups: [buildWorkGroup(), buildStudyGroup()],
    );

    await tester.tap(find.byIcon(LottiIcons.filter));
    await tester.pumpAndSettle();

    final statusField = find.byKey(
      const ValueKey('design-system-task-filter-field-status'),
    );
    await tester.ensureVisible(statusField);
    await tester.pumpAndSettle();
    await tester.tap(statusField);
    await tester.pumpAndSettle();

    // Selection modal content is rendered inline (no separate sheet widget)
    expect(find.byType(DesignSystemCheckbox), findsNWidgets(6));
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.text('Monitoring'), findsOneWidget);
    expect(find.text('Archived'), findsOneWidget);
  });

  testWidgets('renders the same grouped data on phone and desktop widths', (
    tester,
  ) async {
    final groups = [buildWorkGroup(), buildStudyGroup()];

    await pumpPage(
      tester,
      groups: groups,
      mediaQueryData: phoneMediaQueryData,
    );
    expect(find.text('Device Sync'), findsOneWidget);
    expect(find.text('React Course'), findsOneWidget);

    // Set view size so isDesktopLayout actually returns true
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpPage(
      tester,
      groups: groups,
      mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
    );
    expect(find.text('Device Sync'), findsOneWidget);
    expect(find.text('React Course'), findsOneWidget);
    expect(find.byType(DesktopDetailEmptyState), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.width == 432,
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'desktop layout shows detail page when project is selected',
    (tester) async {
      final navService = getIt<NavService>() as MockNavService;
      final selectedNotifier = ValueNotifier<String?>('project-1');
      when(
        () => navService.desktopSelectedProjectId,
      ).thenReturn(selectedNotifier);

      // Suppress errors from the detail page — we only need the
      // branching code in ProjectsTabPage to be exercised.
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (details) {};
      addTearDown(() => FlutterError.onError = originalOnError);

      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
      );

      expect(find.byType(DesktopDetailEmptyState), findsNothing);
      expect(find.byType(ProjectDetailsPage), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('shows no-results message when groups are empty', (
    tester,
  ) async {
    await pumpPage(tester, groups: []);

    expect(
      find.text('Start your first project'),
      findsOneWidget,
    );
    expect(find.text('New Project'), findsOneWidget);

    await tester.tap(find.text('New Project'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCreateForm), findsOneWidget);
  });

  testWidgets('current-empty action switches the project scope to all', (
    tester,
  ) async {
    await pumpPage(
      tester,
      groups: [],
      overviewGroups: [buildWorkGroup()],
    );
    final pageContext = tester.element(find.byType(ProjectsTabPage));
    final container = ProviderScope.containerOf(pageContext);

    expect(find.text(pageContext.messages.projectsScopeAll), findsNWidgets(2));
    tester
        .widget<ProjectsOverviewContent>(
          find.byType(ProjectsOverviewContent),
        )
        .onEmptyAction!();
    await tester.pump();

    expect(
      container.read(projectsFilterControllerProvider).selectedStatusIds,
      isEmpty,
    );
  });

  testWidgets('sort-only changes keep the Current-empty All action', (
    tester,
  ) async {
    await pumpPage(
      tester,
      groups: [],
      overviewGroups: [buildWorkGroup()],
    );
    final pageContext = tester.element(find.byType(ProjectsTabPage));
    final container = ProviderScope.containerOf(pageContext);
    container
        .read(projectsFilterControllerProvider.notifier)
        .setSortMode(ProjectsSortMode.name);
    await tester.pump();

    expect(find.text(pageContext.messages.projectsScopeAll), findsNWidgets(2));
    expect(find.text(pageContext.messages.projectsClearFilters), findsNothing);
    tester
        .widget<ProjectsOverviewContent>(
          find.byType(ProjectsOverviewContent),
        )
        .onEmptyAction!();
    await tester.pump();

    expect(
      container.read(projectsFilterControllerProvider).selectedStatusIds,
      isEmpty,
    );
  });

  testWidgets('filtered-empty action restores the default current view', (
    tester,
  ) async {
    await pumpPage(
      tester,
      groups: [],
      overviewGroups: [buildWorkGroup()],
    );
    final pageContext = tester.element(find.byType(ProjectsTabPage));
    final container = ProviderScope.containerOf(pageContext);
    container
        .read(projectsFilterControllerProvider.notifier)
        .setTextQuery('missing');
    await tester.pump();

    expect(
      find.text(pageContext.messages.projectsClearFilters),
      findsOneWidget,
    );
    tester
        .widget<ProjectsOverviewContent>(
          find.byType(ProjectsOverviewContent),
        )
        .onEmptyAction!();
    await tester.pump();

    final filter = container.read(projectsFilterControllerProvider);
    expect(filter.textQuery, isEmpty);
    expect(filter.selectedStatusIds, currentProjectStatusFilterIds);
  });

  testWidgets('only out-of-date with nothing stale offers to clear the '
      'filter, which resets it', (tester) async {
    await pumpPage(
      tester,
      groups: [],
      overviewGroups: [buildWorkGroup()],
    );
    final pageContext = tester.element(find.byType(ProjectsTabPage));
    final container = ProviderScope.containerOf(pageContext);
    container
        .read(projectsFilterControllerProvider.notifier)
        .setOnlyOutOfDate(onlyOutOfDate: true);
    await tester.pump();

    expect(
      find.text(pageContext.messages.projectsClearFilters),
      findsOneWidget,
    );
    tester
        .widget<ProjectsOverviewContent>(
          find.byType(ProjectsOverviewContent),
        )
        .onEmptyAction!();
    await tester.pump();

    expect(
      container.read(projectsFilterControllerProvider).onlyOutOfDate,
      isFalse,
    );
  });

  testWidgets('filters visible projects by substring search', (tester) async {
    await pumpPage(
      tester,
      groups: [buildWorkGroup(), buildStudyGroup()],
      overrideVisibleGroups: false,
    );

    await tester.enterText(find.byType(TextField), 'sync');
    await tester.pump();

    expect(find.text('Device Sync'), findsOneWidget);
    expect(find.text('API Migration'), findsNothing);
    expect(find.text('React Course'), findsNothing);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Study'), findsNothing);
    expect(find.text('1 project'), findsOneWidget);
  });

  testWidgets('feeds typed, submitted and cleared searches to Recents as '
      'the Projects surface', (tester) async {
    final recents = FakeRecentSearchesController();
    await pumpPage(
      tester,
      groups: [buildWorkGroup(), buildStudyGroup()],
      overrideVisibleGroups: false,
      extraOverrides: [fakeRecentSearches(recents)],
    );

    await tester.enterText(find.byType(TextField), 'sync');
    await tester.pump();
    expect(recents.noted, [(RecentSearchSurface.projects, 'sync')]);
    expect(recents.recorded, isEmpty);

    // The search glyph is the explicit submit: recorded at once.
    await tester.tap(find.byIcon(LottiIcons.search));
    await tester.pump();
    expect(recents.recorded, [(RecentSearchSurface.projects, 'sync')]);

    // Clearing reaches Recents as a change to '', which is what cancels a
    // search still inside its settle window.
    await tester.tap(find.byIcon(LottiIcons.closeCircled));
    await tester.pump();
    expect(recents.noted.last, (RecentSearchSurface.projects, ''));
  });

  testWidgets('shows loading indicator while data is loading', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const ProjectsTabPage(),
        theme: withOverrides(ThemeData.dark(useMaterial3: true)),
        overrides: [
          projectsOverviewProvider.overrideWith(
            (ref) => Stream.value(
              ProjectsOverviewSnapshot(groups: [buildWorkGroup()]),
            ),
          ),
          visibleProjectGroupsProvider.overrideWith(
            (ref) => const AsyncValue<List<ProjectCategoryGroup>>.loading(),
          ),
        ],
      ),
    );
    await tester.pump();

    expect(
      find.byType(CircularProgressIndicator),
      findsOneWidget,
    );
  });

  testWidgets('keeps established projects visible during a provider reload', (
    tester,
  ) async {
    final groups = [buildWorkGroup()];
    // Riverpod uses this exact previous-data shape during dependency reloads.
    final reloading = const AsyncLoading<List<ProjectCategoryGroup>>()
        .copyWithPrevious(
          AsyncData(groups),
          isRefresh: false,
        );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const ProjectsTabPage(),
        // Desktop-wide, so the floating button below can stand in for "the
        // established page, not the loading shell".
        mediaQueryData: desktopLayoutMediaQueryData,
        theme: withOverrides(ThemeData.dark(useMaterial3: true)),
        overrides: [
          projectsOverviewProvider.overrideWith(
            (ref) => Stream.value(ProjectsOverviewSnapshot(groups: groups)),
          ),
          visibleProjectGroupsProvider.overrideWith((ref) => reloading),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('Device Sync'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(DesignSystemFloatingActionButton), findsOneWidget);
  });

  testWidgets('keeps established projects visible when a reload fails', (
    tester,
  ) async {
    final groups = [buildWorkGroup()];
    final failedReload =
        AsyncError<List<ProjectCategoryGroup>>(
          Exception('background refresh failed'),
          StackTrace.empty,
        ).copyWithPrevious(
          AsyncData(groups),
          isRefresh: false,
        );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const ProjectsTabPage(),
        mediaQueryData: desktopLayoutMediaQueryData,
        theme: withOverrides(ThemeData.dark(useMaterial3: true)),
        overrides: [
          projectsOverviewProvider.overrideWith(
            (ref) => Stream.value(ProjectsOverviewSnapshot(groups: groups)),
          ),
          visibleProjectGroupsProvider.overrideWith((ref) => failedReload),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('Device Sync'), findsOneWidget);
    expect(find.text('Error'), findsNothing);
    expect(find.byType(DesignSystemFloatingActionButton), findsOneWidget);
  });

  testWidgets('shows localized error message on failure', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const ProjectsTabPage(),
        theme: withOverrides(ThemeData.dark(useMaterial3: true)),
        overrides: [
          projectsOverviewProvider.overrideWith(
            (ref) => Stream.value(
              ProjectsOverviewSnapshot(groups: [buildWorkGroup()]),
            ),
          ),
          visibleProjectGroupsProvider.overrideWith(
            (ref) => AsyncValue<List<ProjectCategoryGroup>>.error(
              Exception('test'),
              StackTrace.empty,
            ),
          ),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('Error'), findsOneWidget);
  });

  testWidgets(
    'applies filter state when apply button is tapped in the filter modal',
    (tester) async {
      await pumpPage(
        tester,
        groups: [buildWorkGroup(), buildStudyGroup()],
      );

      // Open the filter modal
      await tester.tap(find.byIcon(LottiIcons.filter));
      await tester.pumpAndSettle();

      expect(find.text('Filter projects'), findsOneWidget);

      // Tap the apply button
      final applyButton = find.byKey(
        const ValueKey('design-system-task-filter-apply'),
      );
      await tester.ensureVisible(applyButton);
      await tester.pumpAndSettle();
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      // Verify the filter modal has closed
      expect(find.text('Filter projects'), findsNothing);
    },
  );

  group('active-filter chip row', () {
    testWidgets('is hidden when no status or category filters are selected', (
      tester,
    ) async {
      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
      );

      expect(find.byType(ActiveFilterChip), findsNothing);
    });

    testWidgets(
      'renders one chip per selected status and clears that status when '
      'the chip is tapped',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
        );

        // Seed the filter controller with a status selection before asserting.
        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );
        container
            .read(projectsFilterControllerProvider.notifier)
            .setSelectedStatusIds(
              const {ProjectStatusFilterIds.active},
            );
        await tester.pumpAndSettle();

        expect(find.byType(ActiveFilterChip), findsOneWidget);

        await tester.tap(find.byType(ActiveFilterChip));
        await tester.pumpAndSettle();

        expect(
          container.read(projectsFilterControllerProvider).selectedStatusIds,
          isEmpty,
        );
      },
    );

    testWidgets(
      'renders one chip per selected category and clears that category '
      'when the chip is tapped',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );
        container
            .read(projectsFilterControllerProvider.notifier)
            .setSelectedCategoryIds(const {'work'});
        await tester.pumpAndSettle();

        expect(find.byType(ActiveFilterChip), findsOneWidget);

        await tester.tap(find.byType(ActiveFilterChip));
        await tester.pumpAndSettle();

        expect(
          container.read(projectsFilterControllerProvider).selectedCategoryIds,
          isEmpty,
        );
      },
    );
  });

  testWidgets('the out-of-date filter shows a chip that clears it', (
    tester,
  ) async {
    await pumpPage(tester, groups: [buildWorkGroup()]);
    final pageContext = tester.element(find.byType(ProjectsTabPage));
    final container = ProviderScope.containerOf(pageContext);
    container
        .read(projectsFilterControllerProvider.notifier)
        .setOnlyOutOfDate(onlyOutOfDate: true);
    await tester.pumpAndSettle();

    final chip = find.widgetWithText(
      ActiveFilterChip,
      pageContext.messages.projectsFilterOnlyOutOfDate,
    );
    expect(chip, findsOneWidget);

    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(
      container.read(projectsFilterControllerProvider).onlyOutOfDate,
      isFalse,
    );
    expect(find.byType(ActiveFilterChip), findsNothing);
  });

  group('desktop split layout', () {
    testWidgets(
      'renders a ResizableDivider between list and detail panes so the '
      'user can adjust the list-pane width',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        );

        expect(find.byType(ResizableDivider), findsOneWidget);
        expect(find.byType(ListDetailFocusTraversal), findsOneWidget);
        // And the detail pane is present (empty-state placeholder when no
        // project is selected).
        expect(find.byType(DesktopDetailEmptyState), findsOneWidget);
      },
    );

    testWidgets(
      'dragging the ResizableDivider grows the list pane via '
      'updateListPaneWidth',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );

        // The list pane starts at the default width.
        expect(
          container.read(paneWidthControllerProvider).listPaneWidth,
          defaultListPaneWidth,
        );

        // Drag the divider to the right; onDrag forwards the +dx delta to
        // PaneWidthController.updateListPaneWidth, widening the list pane.
        await tester.drag(
          find.byType(ResizableDivider),
          const Offset(40, 0),
        );
        await tester.pump();

        expect(
          container.read(paneWidthControllerProvider).listPaneWidth,
          defaultListPaneWidth + 40,
        );

        // The list-pane SizedBox reflects the new width.
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is SizedBox && widget.width == defaultListPaneWidth + 40,
          ),
          findsOneWidget,
        );

        // Let the persist debounce timer fire so it does not leak.
        await tester.pump(persistDebounce);
      },
    );
  });

  group('header search wiring', () {
    testWidgets(
      'typing into the search field updates the projects filter '
      'controller textQuery',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );

        await tester.enterText(find.byType(TextField), 'device');
        await tester.pump();

        expect(
          container.read(projectsFilterControllerProvider).textQuery,
          'device',
        );
      },
    );

    testWidgets(
      'clearing the search via the TextField ✕ resets the controller to '
      'an empty query',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );

        await tester.enterText(find.byType(TextField), 'abc');
        await tester.pump();
        expect(
          container.read(projectsFilterControllerProvider).textQuery,
          'abc',
        );

        await tester.enterText(find.byType(TextField), '');
        await tester.pump();

        expect(
          container.read(projectsFilterControllerProvider).textQuery,
          isEmpty,
        );
      },
    );

    testWidgets(
      'tapping the search clear button invokes onSearchCleared, resetting '
      'the query and disabling local-text search mode',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );

        // Seed a non-empty query so the clear (✕) button is rendered and
        // local-text search mode is active.
        await tester.enterText(find.byType(TextField), 'device');
        await tester.pump();
        expect(
          container.read(projectsFilterControllerProvider).searchMode,
          ProjectsSearchMode.localText,
        );

        // Tap the dedicated clear button — this drives onSearchCleared (not
        // the TextField onChanged path).
        await tester.tap(find.byIcon(LottiIcons.closeCircled));
        await tester.pump();

        final state = container.read(projectsFilterControllerProvider);
        expect(state.textQuery, isEmpty);
        expect(state.searchMode, ProjectsSearchMode.disabled);
      },
    );

    testWidgets(
      'tapping the search action button invokes onSearchPressed with the '
      'current text, updating the controller query',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );

        // Type text without committing it through onSearchPressed yet, then
        // reset the controller so we can prove the search-button path writes
        // the query itself.
        await tester.enterText(find.byType(TextField), 'migration');
        await tester.pump();
        container.read(projectsFilterControllerProvider.notifier).filter =
            const ProjectsFilter();
        expect(
          container.read(projectsFilterControllerProvider).textQuery,
          isEmpty,
        );

        // Tap the magnifier action button -> onSearchPressed(currentText).
        await tester.tap(find.byIcon(LottiIcons.search));
        await tester.pump();

        final state = container.read(projectsFilterControllerProvider);
        expect(state.textQuery, 'migration');
        expect(state.searchMode, ProjectsSearchMode.localText);
      },
    );
  });

  group('_ProjectsTabActiveFilters category resolution', () {
    testWidgets(
      'a selected categoryId that is not present remains visible and removable',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );
        container
            .read(projectsFilterControllerProvider.notifier)
            .setSelectedCategoryIds(const {'ghost-category'});
        await tester.pumpAndSettle();

        expect(find.byType(ActiveFilterChip), findsOneWidget);
        expect(find.text('Unavailable category'), findsOneWidget);
      },
    );

    testWidgets(
      'status + category selections render one chip each and update the '
      'controller independently when removed',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage)),
        );
        container.read(projectsFilterControllerProvider.notifier)
          ..setSelectedStatusIds(const {ProjectStatusFilterIds.active})
          ..setSelectedCategoryIds(const {'work'});
        await tester.pumpAndSettle();

        expect(find.byType(ActiveFilterChip), findsNWidgets(2));

        // Remove only the status chip — find its ActiveFilterChip by its
        // descendant "Active" label to disambiguate from any duplicate
        // Text nodes elsewhere in the tree.
        final statusChip = find.ancestor(
          of: find.text('Active').first,
          matching: find.byType(ActiveFilterChip),
        );
        await tester.tap(statusChip.first);
        await tester.pumpAndSettle();

        final state = container.read(projectsFilterControllerProvider);
        expect(state.selectedStatusIds, isEmpty);
        expect(state.selectedCategoryIds, equals({'work'}));
      },
    );
  });

  group('desktop split-view layout', () {
    testWidgets(
      'closing project chat returns focus to Ask after restoring the list',
      (tester) async {
        const scope = QueryScope(kind: QueryScopeKind.project, id: 'p1');
        const size = Size(1200, 900);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final nav = getIt<NavService>() as MockNavService;
        final selected = ValueNotifier<String?>('p1');
        addTearDown(selected.dispose);
        when(() => nav.desktopSelectedProjectId).thenReturn(selected);
        final project = makeTestProject(
          id: 'p1',
          title: 'Penguin habitat',
          categoryId: 'work',
        );
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          mediaQueryData: const MediaQueryData(size: size),
          extraOverrides: [
            queryChatEnabledProvider.overrideWithValue(true),
            queryChatTargetProvider(scope).overrideWith(
              (ref) async => const QueryChatTarget(
                scope: scope,
                label: 'Penguin habitat',
                agent: null,
              ),
            ),
            chatRecorderControllerProvider.overrideWith(
              TranscriptEmittingController.new,
            ),
            projectDetailControllerProvider('p1').overrideWith(
              () => _StubProjectDetailController(project: project),
            ),
            projectDetailRecordProvider('p1').overrideWith(
              (ref) async => makeTestProjectRecord(project: project),
            ),
          ],
        );
        await tester.pump();
        await tester.pump();
        final opener = Focus.of(
          tester.element(
            find.descendant(
              of: find.byType(DsAiDiscButton),
              matching: find.byType(Icon),
            ),
          ),
        )..requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.pump();
        expect(find.text('Device Sync'), findsNothing);
        expect(opener.hasFocus, isFalse);
        await tester.tap(find.byIcon(LottiIcons.close).last);
        await tester.pump();
        await tester.pump();
        expect(find.text('Device Sync'), findsOneWidget);
        expect(opener.hasFocus, isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('project companion includes divider width at docking boundary', (
      tester,
    ) async {
      const scope = QueryScope(kind: QueryScopeKind.project, id: 'p1');
      const size = Size(1400, 900);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final nav = getIt<NavService>() as MockNavService;
      final selected = ValueNotifier<String?>('p1');
      addTearDown(selected.dispose);
      when(() => nav.desktopSelectedProjectId).thenReturn(selected);
      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
        mediaQueryData: const MediaQueryData(size: size),
        extraOverrides: [
          queryChatEnabledProvider.overrideWithValue(true),
          queryChatTargetProvider(scope).overrideWith(
            (ref) async => const QueryChatTarget(
              scope: scope,
              label: 'Penguin habitat',
              agent: null,
            ),
          ),
          chatRecorderControllerProvider.overrideWith(
            TranscriptEmittingController.new,
          ),
          projectDetailControllerProvider(
            'p1',
          ).overrideWith(_StubProjectDetailController.new),
          projectDetailRecordProvider('p1').overrideWith((ref) async => null),
        ],
      );
      final context = tester.element(find.byType(ProjectsTabPage));
      final container = ProviderScope.containerOf(context);
      final panes = container.read(paneWidthControllerProvider.notifier);
      final dividerWidth = tester.getSize(find.byType(ResizableDivider)).width;
      final fittingListWidth =
          size.width -
          QueryCompanion.minimumDockedWidth(context) -
          dividerWidth;
      panes.updateListPaneWidth(
        fittingListWidth -
            container.read(paneWidthControllerProvider).listPaneWidth,
      );
      container.read(queryPaneOpenProvider(scope).notifier).open = true;
      await tester.pump();
      await tester.pump();
      expect(find.text('Device Sync'), findsOneWidget);
      expect(find.byType(DraggableScrollableSheet), findsNothing);

      // One pixel less detail space must suppress the list, keeping chat docked.
      panes.updateListPaneWidth(1);
      await tester.pump();
      await tester.pump();
      expect(find.text('Device Sync'), findsNothing);
      expect(find.byType(DraggableScrollableSheet), findsNothing);
      expect(
        container.read(paneWidthControllerProvider).listPaneCollapsed,
        isFalse,
      );

      panes.updateListPaneWidth(-1);
      await tester.pump();
      await tester.pump();
      expect(find.text('Device Sync'), findsOneWidget);
      expect(find.byType(DraggableScrollableSheet), findsNothing);
      expect(container.read(queryPaneOpenProvider(scope)), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    for (final useSearch in [false, true]) {
      testWidgets('project companion restores its list (search=$useSearch)', (
        tester,
      ) async {
        const scope = QueryScope(kind: QueryScopeKind.project, id: 'p1');
        const size = Size(1200, 900);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final nav = getIt<NavService>() as MockNavService;
        final selected = ValueNotifier<String?>('p1');
        addTearDown(selected.dispose);
        when(() => nav.desktopSelectedProjectId).thenReturn(selected);
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          mediaQueryData: const MediaQueryData(size: size),
          extraOverrides: [
            queryChatEnabledProvider.overrideWithValue(true),
            queryChatTargetProvider(scope).overrideWith(
              (ref) async => const QueryChatTarget(
                scope: scope,
                label: 'Penguin habitat',
                agent: null,
              ),
            ),
            chatRecorderControllerProvider.overrideWith(
              TranscriptEmittingController.new,
            ),
            projectDetailControllerProvider(
              'p1',
            ).overrideWith(_StubProjectDetailController.new),
            projectDetailRecordProvider('p1').overrideWith((ref) async => null),
          ],
        );
        final context = tester.element(find.byType(ProjectsTabPage));
        final container = ProviderScope.containerOf(context);
        final list = tester.element(find.byType(ProjectsOverviewContent));
        final detail = tester.element(find.byType(ProjectDetailsPage));
        container.read(queryPaneOpenProvider(scope).notifier).open = true;
        await tester.pump();
        await tester.pump();
        expect(find.text('Device Sync'), findsNothing);
        expect(
          tester.element(
            find.byType(ProjectsOverviewContent, skipOffstage: false),
          ),
          same(list),
        );
        expect(
          container.read(paneWidthControllerProvider).listPaneCollapsed,
          isFalse,
        );
        if (useSearch) {
          final commands = AppCommandControllerProvider.of(
            tester.element(find.byType(ProjectDetailsPage)),
          );
          expect(
            await commands.invoke(context, AppCommandId.focusSearch),
            isTrue,
          );
        } else {
          await tester.tap(
            find.byKey(const ValueKey('projects-show-list-pane')),
          );
        }
        await tester.pump();
        await tester.pump();
        expect(container.read(queryPaneOpenProvider(scope)), isFalse);
        expect(find.text('Device Sync'), findsOneWidget);
        expect(tester.element(find.byType(ProjectDetailsPage)), same(detail));
        expect(
          tester.element(find.byType(ProjectsOverviewContent)),
          same(list),
        );
        if (useSearch) {
          expect(
            tester
                .widget<TextField>(find.byType(TextField))
                .focusNode!
                .hasFocus,
            isTrue,
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    testWidgets(
      'wide viewport renders list pane + divider + empty detail state',
      (tester) async {
        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
        );

        // Split view: the list scaffold sits beside a drag divider, and
        // with no selection the detail pane shows the empty state.
        expect(find.byType(ResizableDivider), findsOneWidget);
        expect(find.byType(DesktopDetailEmptyState), findsOneWidget);
        expect(find.text('Device Sync'), findsOneWidget);
      },
    );

    testWidgets(
      'selecting a project id swaps the empty state for ProjectDetailsPage',
      (tester) async {
        final nav = getIt<NavService>() as MockNavService;
        final selected = ValueNotifier<String?>(null);
        when(() => nav.desktopSelectedProjectId).thenReturn(selected);

        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
          extraOverrides: [
            // The embedded detail page needs its own provider graph;
            // stub the pieces it watches so the swap itself is testable.
            projectDetailControllerProvider('p1').overrideWith(
              _StubProjectDetailController.new,
            ),
            projectDetailRecordProvider('p1').overrideWith(
              (ref) async => null,
            ),
          ],
        );
        expect(find.byType(DesktopDetailEmptyState), findsOneWidget);

        selected.value = 'p1';
        await tester.pump();
        await tester.pump();

        expect(find.byType(DesktopDetailEmptyState), findsNothing);
        expect(find.byType(ProjectDetailsPage), findsOneWidget);
      },
    );

    testWidgets(
      'focus mode hides and restores the selected project list without '
      'discarding it',
      (tester) async {
        final nav = getIt<NavService>() as MockNavService;
        final selected = ValueNotifier<String?>('p1');
        addTearDown(selected.dispose);
        when(() => nav.desktopSelectedProjectId).thenReturn(selected);

        await pumpPage(
          tester,
          groups: [buildWorkGroup()],
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
          extraOverrides: [
            projectDetailControllerProvider('p1').overrideWith(
              _StubProjectDetailController.new,
            ),
            projectDetailRecordProvider('p1').overrideWith(
              (ref) async => null,
            ),
          ],
        );

        expect(
          find.byKey(const ValueKey('projects-hide-list-pane')),
          findsOneWidget,
        );
        final detailElement = tester.element(find.byType(ProjectDetailsPage));
        await tester.tap(
          find.byKey(const ValueKey('projects-hide-list-pane')),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Device Sync'), findsNothing);
        expect(
          find.text('Device Sync', skipOffstage: false),
          findsOneWidget,
        );
        expect(find.byType(ResizableDivider), findsNothing);
        expect(find.byType(ProjectDetailsPage), findsOneWidget);
        expect(tester.element(find.byType(ProjectDetailsPage)), detailElement);
        expect(
          find.byKey(const ValueKey('projects-show-list-pane')),
          findsOneWidget,
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProjectsTabPage, skipOffstage: false)),
        );
        expect(
          container.read(paneWidthControllerProvider).listPaneCollapsed,
          isTrue,
        );

        await tester.tap(
          find.byKey(const ValueKey('projects-show-list-pane')),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Device Sync'), findsOneWidget);
        expect(find.byType(ResizableDivider), findsOneWidget);
        expect(tester.element(find.byType(ProjectDetailsPage)), detailElement);
        expect(
          container.read(paneWidthControllerProvider).listPaneCollapsed,
          isFalse,
        );
      },
    );

    testWidgets('focus-search restores a hidden project list before focusing', (
      tester,
    ) async {
      final nav = getIt<NavService>() as MockNavService;
      final selected = ValueNotifier<String?>('p1');
      addTearDown(selected.dispose);
      when(() => nav.desktopSelectedProjectId).thenReturn(selected);

      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
        mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
        extraOverrides: [
          projectDetailControllerProvider('p1').overrideWith(
            _StubProjectDetailController.new,
          ),
          projectDetailRecordProvider('p1').overrideWith(
            (ref) async => null,
          ),
        ],
      );
      final pageContext = tester.element(find.byType(ProjectsTabPage));
      final container = ProviderScope.containerOf(pageContext);
      container.read(paneWidthControllerProvider.notifier).collapseListPane();
      await tester.pump();
      await tester.pump();

      expect(find.byType(TextField), findsNothing);
      expect(find.byType(TextField, skipOffstage: false), findsOneWidget);

      final commandController = AppCommandControllerProvider.of(
        tester.element(find.byType(ProjectDetailsPage)),
      );
      expect(
        await commandController.invoke(pageContext, AppCommandId.focusSearch),
        isTrue,
      );
      await tester.pump();
      await tester.pump();

      expect(
        container.read(paneWidthControllerProvider).listPaneCollapsed,
        isFalse,
      );
      final search = tester.widget<TextField>(find.byType(TextField));
      expect(search.focusNode?.hasFocus, isTrue);
    });

    testWidgets('does not hide a project list without a selected detail', (
      tester,
    ) async {
      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
        mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProjectsTabPage)),
      );
      container.read(paneWidthControllerProvider.notifier).collapseListPane();
      await tester.pump();

      expect(find.text('Device Sync'), findsOneWidget);
      expect(find.byType(ResizableDivider), findsOneWidget);
      expect(
        find.byKey(const ValueKey('projects-hide-list-pane')),
        findsNothing,
      );
    });

    testWidgets('a forced-visible project list remains resizable', (
      tester,
    ) async {
      await pumpPage(
        tester,
        groups: [buildWorkGroup()],
        mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProjectsTabPage)),
      );
      container.read(paneWidthControllerProvider.notifier).collapseListPane();
      await tester.pump();

      await tester.drag(
        find.byType(ResizableDivider),
        const Offset(40, 0),
      );
      await tester.pump();

      final paneWidths = container.read(paneWidthControllerProvider);
      expect(paneWidths.listPaneCollapsed, isTrue);
      expect(paneWidths.listPaneWidth, defaultListPaneWidth + 40);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.width == defaultListPaneWidth + 40,
        ),
        findsOneWidget,
      );

      await tester.pump(persistDebounce);
    });
  });
}
