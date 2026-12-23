/// Deterministic manual screenshots for the production Projects surfaces.
///
/// The fixtures extend the shared Intergalactic Penguin Logistics world with
/// several distinct projects, real project health/report data, and linked
/// tasks. Captures render [ProjectsTabPage], [ProjectDetailsPage], and the
/// production filter/create modals directly; no Widgetbook or showcase host is
/// involved.
///
/// Opt in with an external output directory:
/// `LOTTI_SCREENSHOT_DIR=/tmp/projects fvm flutter test \
///   test/features/projects/ui/pages/projects_manual_screenshots_test.dart`
library;

import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/projects_overview_models.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/project_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_filter_shared.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/projects/state/project_detail_controller.dart';
import 'package:lotti/features/projects/state/project_detail_record_provider.dart';
import 'package:lotti/features/projects/state/project_providers.dart';
import 'package:lotti/features/projects/ui/model/project_list_detail_models.dart';
import 'package:lotti/features/projects/ui/pages/project_detail_page.dart';
import 'package:lotti/features/projects/ui/pages/project_details_page.dart';
import 'package:lotti/features/projects/ui/pages/projects_tab_page.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_next_steps_summary.dart';
import 'package:lotti/features/projects/ui/widgets/project_create_modal.dart';
import 'package:lotti/features/projects/ui/widgets/project_mobile_detail_content.dart';
import 'package:lotti/features/tasks/ui/cover_art_thumbnail.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/widgets/media/thumb_hash_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/manual_demo_world.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../helpers/target_platform.dart';
import '../../../../helpers/task_progress_test_controller.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../test_utils.dart';

const _subdir = 'projects';
const _projectWaddleId = 'project-waddle';

/// The covers worn by the three tasks linked to Project Waddle.
final Set<String> _taskCoverIds = {
  manualHabitatCoverImageId,
  manualFishFeederCoverImageId,
  manualSardineCargoCoverImageId,
};

/// Time tracked on each project's tasks.
const _projectTimeSpent = <String, Duration>{
  _projectWaddleId: Duration(hours: 5, minutes: 30),
  'europa-sardine-cold-chain': Duration(hours: 31, minutes: 15),
  'penguin-passenger-treaty': Duration(hours: 3, minutes: 40),
  'orbital-ice-garden': Duration(hours: 12),
};

String _t(String en, String de) => manualScreenshotText(en: en, de: de);

final AiConfigModel _manualProjectAgentModel = manualDemoAiModels.firstWhere(
  (model) => model.id == manualWaddleCommandModelId,
);
final AiConfigInferenceProvider _manualProjectAgentProvider =
    manualDemoAiProviders.firstWhere(
      (provider) => provider.id == manualMissionControlProviderId,
    );
final _manualProjectAgentSetup = ResolvedAgentSetup(
  status: AgentSetupResolutionStatus.resolved,
  profile: ResolvedProfile(
    thinkingModelId: _manualProjectAgentModel.providerModelId,
    thinkingProvider: _manualProjectAgentProvider,
    thinkingModel: _manualProjectAgentModel,
  ),
  source: AgentSetupResolutionSource.baseProfile,
  setupOrigin: AgentInferenceSetupOrigin.user,
);

AppLocalizations _messages(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(AppCommandHost)))!;

class _ManualProjectDetailController extends ProjectDetailController {
  new(this._record) : super(_record.project.meta.id);

  final ProjectRecord _record;

  @override
  ProjectDetailState build() => ProjectDetailState(
    project: _record.project,
    linkedTasks: _record.highlightedTaskSummaries
        .map((summary) => summary.task)
        .toList(growable: false),
    isLoading: false,
    isSaving: false,
    hasChanges: false,
  );

  @override
  void updateTitle(String title) {}

  @override
  void updateDescription(String description) {}

  @override
  void updateTargetDate(DateTime? targetDate) {}

  @override
  void updateCategoryId(String? categoryId) {}

  @override
  void updateStatus(ProjectStatus newStatus) {}

  @override
  Future<void> saveChanges() async {}
}

Widget _app({
  required Widget home,
  required Brightness brightness,
  required ScreenshotDevice device,
  required List<Override> overrides,
  required TargetPlatform platform,
}) {
  return RepaintBoundary(
    key: screenshotBoundaryKey,
    child: ProviderScope(
      overrides: withServiceOverrides(overrides),
      child: MediaQuery(
        data: MediaQueryData(size: device.size),
        child: MaterialApp(
          builder: LegacyMaterialBridge.builder,
          debugShowCheckedModeBanner: false,
          theme: brightness == Brightness.dark
              ? DesignSystemTheme.dark()
              : DesignSystemTheme.light(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: manualScreenshotLocale,
          home: AppCommandHost(
            handlers: const {},
            platform: platform,
            child: Material(
              type: MaterialType.transparency,
              child: home,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'projects manual screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture manual screenshots.',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);

  late ManualDemoWorld world;
  late List<CategoryDefinition> categories;
  late List<ProjectRecord> records;
  late List<ProjectCategoryGroup> groups;
  late ValueNotifier<String?> selectedProjectId;
  late Directory documentsDirectory;

  setUp(() async {
    world = ManualDemoWorld.penguinLogistics();
    // The project task list draws each task's cover art, so this suite needs
    // the catalog pixels on disk the way the tasks and day-plan suites do.
    documentsDirectory = Directory.systemTemp.createTempSync(
      'lotti-manual-projects-',
    );
    // Only the three covers the project's tasks show: installing, transcoding
    // and priming the whole catalog runs once per case and doubled the suite.
    // Transcoded to PNG because the headless engine can leave a resized WebP
    // decode pending forever, which is what an empty cover square is.
    await transcodeManualDemoMediaToPng(
      await installManualDemoMedia(
        world,
        documentsDirectory,
        images: _taskCoverIds.map(world.coverImageById),
      ),
    );
    final missionControl = CategoryTestUtils.createTestCategory(
      id: 'manual-mission-control',
      name: _t('Mission Control', 'Missionskontrolle'),
      color: '#6750A4',
    );
    final fishDiplomacy = CategoryTestUtils.createTestCategory(
      id: 'manual-fish-diplomacy',
      name: _t('Fish Diplomacy', 'Fischdiplomatie'),
      color: '#FBA337',
    );
    final humanMaintenance = CategoryTestUtils.createTestCategory(
      id: 'manual-human-maintenance',
      name: _t('Human Maintenance', 'Menschenwartung'),
      color: '#3CB371',
    );
    categories = [
      world.category,
      missionControl,
      fishDiplomacy,
      humanMaintenance,
    ];

    ProjectEntry project({
      required String id,
      required String title,
      required ProjectStatus status,
      required CategoryDefinition category,
      required DateTime targetDate,
    }) => makeTestProject(
      id: id,
      title: title,
      status: status,
      categoryId: category.id,
      targetDate: targetDate,
      createdAt: DateTime(2026, 7),
    );

    final projectWaddle =
        project(
          id: _projectWaddleId,
          title: 'Project Waddle',
          status: ProjectStatus.active(
            id: 'project-waddle-active',
            createdAt: DateTime(2026, 7, 2),
            utcOffset: 120,
          ),
          category: world.category,
          targetDate: DateTime(2026, 8),
        ).copyWith(
          entryText: EntryText(
            plainText: _t(
              'Prepare the orbital habitat demo and keep every penguin-safe '
                  'launch dependency visible.',
              'Bereite die Demo des Orbital-Habitats vor und halte alle '
                  'pinguinsicheren Startabhängigkeiten sichtbar.',
            ),
          ),
        );
    Task completedTask(String id, String title, int daysAgo) {
      final task = makeTestTask(
        id: id,
        title: title,
        createdAt: manualDemoNow.subtract(Duration(days: daysAgo + 2)),
      );
      return task.copyWith(
        data: task.data.copyWith(
          status: TaskStatus.done(
            id: '$id-done',
            createdAt: manualDemoNow.subtract(Duration(days: daysAgo)),
            utcOffset: 120,
          ),
        ),
      );
    }

    final completedTasks = [
      completedTask(
        'habitat-pressure-seals',
        _t('Pressure-test habitat seals', 'Habitatdichtungen druckprüfen'),
        6,
      ),
      completedTask(
        'penguin-passenger-count',
        _t(
          'Confirm penguin passenger count',
          'Pinguin-Passagierzahl bestätigen',
        ),
        5,
      ),
      completedTask(
        'cargo-routing-check',
        _t('Verify orbital cargo routing', 'Orbitale Frachtrouten prüfen'),
        4,
      ),
      completedTask(
        'mission-control-briefing',
        _t('Brief Mission Control', 'Missionskontrolle einweisen'),
        3,
      ),
      completedTask(
        'emergency-fish-reserves',
        _t('Load emergency fish reserves', 'Notfall-Fischvorräte laden'),
        2,
      ),
    ];
    final coldChain = project(
      id: 'europa-sardine-cold-chain',
      title: _t('Europa sardine cold chain', 'Europa-Sardinenkühlkette'),
      status: ProjectStatus.monitoring(
        id: 'cold-chain-monitoring',
        createdAt: DateTime(2026, 7, 3),
        utcOffset: 120,
      ),
      category: missionControl,
      targetDate: DateTime(2026, 8, 14),
    );
    final passengerTreaty = project(
      id: 'penguin-passenger-treaty',
      title: _t('Penguin passenger treaty', 'Pinguin-Passagiervertrag'),
      status: ProjectStatus.open(
        id: 'passenger-treaty-open',
        createdAt: DateTime(2026, 7, 4),
        utcOffset: 120,
      ),
      category: fishDiplomacy,
      targetDate: DateTime(2026, 9, 3),
    );
    final iceGarden = project(
      id: 'orbital-ice-garden',
      title: _t(
        'Orbital ice-garden wellness program',
        'Wellnessprogramm im orbitalen Eisgarten',
      ),
      status: ProjectStatus.completed(
        id: 'ice-garden-completed',
        createdAt: DateTime(2026, 7, 5),
        utcOffset: 120,
      ),
      category: humanMaintenance,
      targetDate: DateTime(2026, 7, 12),
    );

    records = [
      makeTestProjectRecord(
        project: projectWaddle,
        category: world.category,
        healthMetrics: makeTestProjectHealthMetrics(
          rationale: _t(
            'Habitat telemetry is stable; the zero-gravity feeder remains '
                'the only launch blocker.',
            'Die Habitattelemetrie ist stabil; der Schwerelos-Futterautomat '
                'bleibt der einzige Startblocker.',
          ),
          confidence: 0.91,
        ),
        completedTaskCount: 5,
        totalTaskCount: 8,
        aiSummary: _t(
          'Project Waddle is on track for the orbital habitat demo. Clear '
              'the fish-feeder blocker before the emperor penguin roll call.',
          'Project Waddle liegt für die Demo des Orbital-Habitats im Plan. '
              'Löse den Futterautomaten-Blocker vor dem Zählappell der '
              'Kaiserpinguine.',
        ),
        reportContent: _t(
          'Pressure seals and cargo routing are green. Mission Control is '
              'waiting on the final feeder calibration and passenger manifest.',
          'Druckdichtungen und Frachtrouting sind grün. Die Missionskontrolle '
              'wartet auf die finale Futterautomaten-Kalibrierung und die '
              'Passagierliste.',
        ),
        reportUpdatedAt: manualDemoNow.subtract(const Duration(hours: 2)),
        highlightedTaskSummaries: [
          makeTestTaskSummary(
            task: world.orbitalHabitatTask,
            oneLiner: _t(
              'Pressure stable · 37 penguins accounted for',
              'Druck stabil · 37 Pinguine vollzählig',
            ),
          ),
          makeTestTaskSummary(
            task: world.fishFeederTask.copyWith(
              data: world.fishFeederTask.data.copyWith(
                status: TaskStatus.blocked(
                  id: 'fish-feeder-blocked',
                  createdAt: manualDemoNow.subtract(
                    const Duration(hours: 3),
                  ),
                  utcOffset: 120,
                  reason: _t(
                    'Calibration sends food toward Mission Control.',
                    'Die Kalibrierung schickt Futter zur Missionskontrolle.',
                  ),
                ),
              ),
            ),
            estimatedDuration: const Duration(hours: 1, minutes: 30),
            oneLiner: _t(
              'The feeder still launches lunch toward Mission Control',
              'Der Automat schleudert das Mittagessen noch zur Missionskontrolle',
            ),
          ),
          makeTestTaskSummary(
            task: world.sardineCargoTask,
            estimatedDuration: const Duration(minutes: 45),
            oneLiner: _t(
              'Europa cold-chain manifest ready to reconcile',
              'Europa-Kühlkettenmanifest bereit zum Abgleich',
            ),
          ),
          for (final task in completedTasks)
            makeTestTaskSummary(
              task: task,
              estimatedDuration: const Duration(minutes: 30),
            ),
        ],
        highlightedTasksTotalDuration: const Duration(hours: 6, minutes: 45),
      ),
      makeTestProjectRecord(
        project: coldChain,
        category: missionControl,
        totalTaskCount: 6,
        blockedTaskCount: 0,
        aiSummary: _t(
          'Cargo temperatures are holding across the Europa relay.',
          'Die Frachttemperaturen bleiben entlang des Europa-Relais stabil.',
        ),
      ),
      makeTestProjectRecord(
        project: passengerTreaty,
        category: fishDiplomacy,
        completedTaskCount: 1,
        totalTaskCount: 4,
        aiSummary: _t(
          'Legal still has not decided whether Sir Flaps-a-Lot is cargo.',
          'Die Rechtsabteilung hat noch nicht entschieden, ob Sir Flaps-a-Lot '
              'als Fracht gilt.',
        ),
      ),
      makeTestProjectRecord(
        project: iceGarden,
        category: humanMaintenance,
        completedTaskCount: 5,
        blockedTaskCount: 0,
        aiSummary: _t(
          'The quiet-lap experiment completed without a headset.',
          'Das Experiment mit der stillen Runde endete ohne Headset.',
        ),
      ),
    ];
    final rawGroups = ProjectListData(
      categories: categories,
      projects: records,
      currentTime: manualDemoNow,
    ).overviewSnapshot.groups;
    String oneLinerFor(String projectId) => switch (projectId) {
      _projectWaddleId => _t(
        'Orbital launch readiness and habitat safety',
        'Orbitale Startbereitschaft und Habitatsicherheit',
      ),
      'europa-sardine-cold-chain' => _t(
        'Keep every cargo pod below the emergency fish ceiling',
        'Jede Frachtkapsel unter der Fisch-Notfallgrenze halten',
      ),
      'penguin-passenger-treaty' => _t(
        'Settle the passenger-versus-cargo question before launch',
        'Passagier-oder-Fracht-Frage vor dem Start klären',
      ),
      _ => _t(
        'One quiet lap around the orbital ice garden',
        'Eine stille Runde durch den orbitalen Eisgarten',
      ),
    };
    groups = [
      for (final group in rawGroups)
        group.copyWith(
          projects: [
            for (final item in group.projects)
              ProjectListItemData(
                project: item.project,
                category: item.category,
                taskRollup: ProjectTaskRollupData(
                  totalTaskCount: item.taskRollup.totalTaskCount,
                  completedTaskCount: item.taskRollup.completedTaskCount,
                  timeSpent: _projectTimeSpent[item.project.meta.id]!,
                ),
                oneLiner: oneLinerFor(item.project.meta.id),
              ),
          ],
        ),
    ];

    selectedProjectId = ValueNotifier<String?>(null);
    final navService = MockNavService();
    final userActivityService = MockUserActivityService();
    final entitiesCache = MockEntitiesCacheService();
    final editorStateService = MockEditorStateService();
    when(
      () => editorStateService.getUnsavedStream(any(), any()),
    ).thenAnswer((_) => const Stream.empty());

    when(userActivityService.updateActivity).thenReturn(null);
    when(() => navService.desktopSelectedProjectId).thenReturn(
      selectedProjectId,
    );
    when(() => navService.isDesktopMode).thenReturn(false);
    // The project action bar's recording row asks which page is on screen.
    when(() => navService.activeRoute).thenReturn('/projects');
    when(
      () => navService.activeRouteChanges,
    ).thenReturn(ValueNotifier<String>('/projects'));
    when(
      () => navService.beamToNamed(any(), data: any(named: 'data')),
    ).thenReturn(null);
    when(() => entitiesCache.sortedCategories).thenReturn(categories);
    when(() => entitiesCache.showPrivateEntries).thenReturn(true);
    when(() => entitiesCache.getCategoryById(any())).thenAnswer(
      (invocation) {
        final id = invocation.positionalArguments.first as String?;
        return categories.where((category) => category.id == id).firstOrNull;
      },
    );

    final mocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<Directory>(documentsDirectory)
          ..registerSingleton<EditorStateService>(editorStateService)
          ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
          ..registerSingleton<NavService>(navService)
          ..registerSingleton<UserActivityService>(userActivityService)
          ..registerSingleton<EntitiesCacheService>(entitiesCache);
      },
    );
    // The task rows resolve their cover art through `EntryController`, which
    // reads the image entry out of the journal.
    when(
      () => mocks.journalDb.journalEntityById(any()),
    ).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as String;
      // A full event-loop turn, the way a real Drift lookup crosses a timer
      // boundary — controllers that chain on this only settle correctly then.
      await Future<void>.delayed(Duration.zero);
      return world.entityById(id);
    });
  });

  tearDown(() async {
    selectedProjectId.dispose();
    await tearDownTestGetIt();
    if (documentsDirectory.existsSync()) {
      documentsDirectory.deleteSync(recursive: true);
    }
  });

  List<Override> overrides() => withServiceOverrides([
    projectsOverviewProvider.overrideWith(
      (ref) => Stream.value(ProjectsOverviewSnapshot(groups: groups)),
    ),
    for (final record in records) ...[
      projectDetailControllerProvider(record.project.meta.id).overrideWith(
        () => _ManualProjectDetailController(record),
      ),
      projectHealthMetricsProvider(record.project.meta.id).overrideWith(
        (ref) async => record.healthMetrics,
      ),
      projectDetailRecordProvider(record.project.meta.id).overrideWith(
        (ref) async => record,
      ),
      projectAgentProvider(record.project.meta.id).overrideWith(
        (ref) async => AgentDomainEntity.agent(
          id: 'manual-agent-${record.project.meta.id}',
          agentId: 'manual-agent-${record.project.meta.id}',
          kind: 'project_agent',
          displayName: '${record.project.data.title} Agent',
          lifecycle: AgentLifecycle.active,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: 'manual-state-${record.project.meta.id}',
          config: const AgentConfig(),
          createdAt: manualDemoNow.subtract(const Duration(days: 30)),
          updatedAt: manualDemoNow.subtract(const Duration(hours: 2)),
          vectorClock: null,
        ),
      ),
    ],
    for (final summary in records.first.highlightedTaskSummaries)
      taskProgressControllerProvider(summary.task.meta.id).overrideWith(
        () => TestTaskProgressController(
          progress: switch (summary.task.meta.id) {
            // Over its estimate.
            final id when id == world.fishFeederTask.meta.id => const Duration(
              hours: 2,
              minutes: 10,
            ),
            final id when id == world.orbitalHabitatTask.meta.id =>
              const Duration(minutes: 50),
            final id when id == world.sardineCargoTask.meta.id => Duration.zero,
            _ => const Duration(minutes: 30),
          },
          estimate: summary.estimatedDuration,
        ),
      ),
    projectDetailNowProvider.overrideWithValue(() => manualDemoNow),
    quietProjectRecorder,
    agentIsRunningProvider.overrideWith(
      (ref, agentId) => const Stream<bool>.empty(),
    ),
    taskAgentResolvedSetupProvider.overrideWith(
      (ref, agentId) async => _manualProjectAgentSetup,
    ),
  ]);

  Future<void> pumpSurface(
    WidgetTester tester, {
    required ScreenshotDevice device,
    required Brightness brightness,
    required Widget mobile,
    required Widget desktop,
    String? selectedId,
  }) async {
    applyScreenshotDevice(tester, device);
    // Seeded before the first frame so the cover squares paint the same
    // bitmap every run; the headless engine can otherwise leave a resized
    // decode pending forever.
    await primeManualDemoCoverArt(
      tester,
      documentsDirectory: documentsDirectory,
      world: world,
      imageIds: _taskCoverIds,
      extents: const [48, 96, 144, 216],
    );
    selectedProjectId.value = selectedId;
    final platform = device.isPhone
        ? TargetPlatform.android
        : TargetPlatform.linux;
    await withTargetPlatform(platform, () async {
      await withClock(Clock.fixed(manualDemoNow), () async {
        await tester.pumpWidget(
          _app(
            home: device.isPhone ? mobile : desktop,
            brightness: brightness,
            device: device,
            overrides: withServiceOverrides(overrides()),
            platform: platform,
          ),
        );
        await settleFrames(tester, 10);
      });
    });
  }

  for (final device in [proDevice, desktopDevice]) {
    final viewport = device.isPhone ? 'mobile' : 'desktop';
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final theme = brightness.name;

      testWidgets('$viewport project list — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          mobile: const ProjectsTabPage(),
          desktop: const ProjectsTabPage(),
        );
        expect(find.text('Project Waddle'), findsOneWidget);
        expect(
          find.text(
            _t('Europa sardine cold chain', 'Europa-Sardinenkühlkette'),
          ),
          findsOneWidget,
        );
        expect(
          find.text(_t('Penguin Operations', 'Pinguinbetrieb')),
          findsWidgets,
        );
        expect(
          find.text(
            _t(
              'Orbital ice-garden wellness program',
              'Wellnessprogramm im orbitalen Eisgarten',
            ),
          ),
          findsNothing,
          reason: 'The production Current filter excludes completed projects.',
        );
        await captureScreenshot(
          tester,
          'projects_list_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      testWidgets('$viewport project detail — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          mobile: const ProjectDetailsPage(projectId: _projectWaddleId),
          desktop: const ProjectsTabPage(),
          selectedId: _projectWaddleId,
        );
        expect(find.text('Project Waddle'), findsWidgets);
        expect(
          find.text(_messages(tester).aiCardTitle),
          findsOneWidget,
          reason: 'The project detail leads with the AI summary.',
        );
        await captureScreenshot(
          tester,
          'projects_detail_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      testWidgets('$viewport project tasks — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          mobile: const ProjectDetailsPage(projectId: _projectWaddleId),
          desktop: const ProjectsTabPage(),
          selectedId: _projectWaddleId,
        );
        final details = find.byType(ProjectMobileDetailContent);
        final detailScrollable = find.descendant(
          of: details,
          matching: find.byType(Scrollable),
        );
        final projectTasksHeader = find.text(
          _messages(tester).projectShowcaseProjectTasksTab,
        );
        await tester.scrollUntilVisible(
          projectTasksHeader,
          320,
          scrollable: detailScrollable.first,
        );
        await Scrollable.ensureVisible(
          tester.element(projectTasksHeader),
          alignment: 0.05,
        );
        await settleFrames(tester, 4);
        expect(
          find.text(
            _t(
              'Inspect orbital penguin habitat',
              'Pinguin-Habitat im Orbit inspizieren',
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            _t(
              'Recalibrate the zero-gravity fish feeder',
              'Schwerelosen Fischfütterer neu kalibrieren',
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            _t(
              'Confirm the interplanetary sardine cargo pods',
              'Interplanetare Sardinen-Frachtkapseln bestätigen',
            ),
          ),
          findsOneWidget,
        );
        // The three linked tasks carry catalog cover art, and the capture is
        // only evidence of the thumbnails if their pictures actually painted.
        expect(find.byType(CoverArtThumbnail), findsNWidgets(3));
        expect(
          tester
              .widgetList<CoverArtThumbnail>(find.byType(CoverArtThumbnail))
              .map((thumbnail) => thumbnail.imageId)
              .toSet(),
          _taskCoverIds,
        );
        // Each square cross-fades its ThumbHash stand-in into the real file,
        // so both are in the tree; the capture is only evidence once the
        // artwork itself has resolved.
        final painted = tester
            .widgetList<Image>(
              find.descendant(
                of: find.byType(CoverArtThumbnail),
                matching: find.byType(Image),
              ),
            )
            .where((image) => image.image is! ThumbHashImage);
        expect(painted, hasLength(3));
        await captureScreenshot(
          tester,
          'projects_tasks_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      testWidgets('$viewport project agent — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          mobile: const ProjectDetailsPage(projectId: _projectWaddleId),
          desktop: const ProjectsTabPage(),
          selectedId: _projectWaddleId,
        );
        final details = find.byType(ProjectMobileDetailContent);
        final detailScrollable = find.descendant(
          of: details,
          matching: find.byType(Scrollable),
        );
        final reportSummary = find.textContaining(
          _t(
            'Project Waddle is on track for the orbital habitat demo. Clear '
                'the fish-feeder blocker before the emperor penguin roll call.',
            'Project Waddle liegt für die Demo des Orbital-Habitats im Plan. '
                'Löse den Futterautomaten-Blocker vor dem Zählappell der '
                'Kaiserpinguine.',
          ),
        );
        await tester.scrollUntilVisible(
          reportSummary,
          320,
          scrollable: detailScrollable.first,
        );
        await Scrollable.ensureVisible(
          tester.element(reportSummary),
          alignment: 0.15,
        );
        await settleFrames(tester, 4);
        expect(
          find.text(_messages(tester).projectHealthBandOnTrack),
          findsOneWidget,
        );
        // Built the way the card builds it, so every manual locale matches;
        // the fixed clock puts the report exactly two hours back.
        final messages = _messages(tester);
        expect(
          find.text(
            messages.projectBriefUpdated(
              formatProjectNextStepsAge(messages, const Duration(hours: 2)),
            ),
          ),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'projects_agent_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      testWidgets('$viewport project filters — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          mobile: const ProjectsTabPage(),
          desktop: const ProjectsTabPage(),
        );
        await tester.tap(find.byIcon(LottiIcons.filter));
        await settleFrames(tester, 6);
        final messages = _messages(tester);
        expect(
          find.text(messages.projectsFilterTooltip),
          findsOneWidget,
        );
        expect(
          find.text(stripTrailingColon(messages.projectsFilterStatusLabel)),
          findsOneWidget,
        );
        expect(
          find.text(stripTrailingColon(messages.taskCategoryLabel)),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'projects_filters_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      testWidgets('$viewport project create — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          mobile: const ProjectsTabPage(),
          desktop: const ProjectsTabPage(),
        );
        final context = tester.element(find.byType(ProjectsTabPage));
        unawaited(
          showProjectCreateModal(
            context: context,
            categoryId: manualDemoCategoryId,
          ),
        );
        await settleFrames(tester, 6);
        expect(find.byType(ProjectCreateForm), findsOneWidget);
        await tester.enterText(
          find.descendant(
            of: find.byType(DesignSystemTextInput),
            matching: find.byType(TextField),
          ),
          _t(
            'Establish the lunar sardine reserve',
            'Lunare Sardinenreserve einrichten',
          ),
        );
        await settleFrames(tester, 2);
        expect(
          find.text(_t('Penguin Operations', 'Pinguinbetrieb')),
          findsWidgets,
        );
        expect(
          find.text(
            _t(
              'Establish the lunar sardine reserve',
              'Lunare Sardinenreserve einrichten',
            ),
          ),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'projects_create_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      testWidgets('$viewport project settings editor — $theme', (
        tester,
      ) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          mobile: const ProjectDetailPage(
            projectId: _projectWaddleId,
            returnPath: '/projects/$_projectWaddleId',
          ),
          desktop: const ProjectDetailPage(
            projectId: _projectWaddleId,
            returnPath: '/projects/$_projectWaddleId',
          ),
        );
        final messages = _messages(tester);
        expect(find.text(messages.projectDetailTitle), findsOneWidget);
        expect(find.text(messages.projectStatusChangeTitle), findsOneWidget);
        expect(find.text('Project Waddle'), findsOneWidget);
        expect(find.text(messages.projectTargetDateLabel), findsOneWidget);
        expect(
          find.text(messages.projectShowcaseDescriptionTitle),
          findsOneWidget,
        );
        expect(find.text(messages.habitCategoryLabel), findsOneWidget);
        expect(find.text(messages.designSystemBackLabel), findsOneWidget);
        expect(find.text(messages.projectHealthSectionTitle), findsNothing);
        expect(find.text(messages.cancelButton), findsOneWidget);
        expect(find.text(messages.saveButton), findsOneWidget);
        await captureScreenshot(
          tester,
          'projects_editor_${viewport}_$theme',
          subdir: _subdir,
        );
      });
    }
  }
}
