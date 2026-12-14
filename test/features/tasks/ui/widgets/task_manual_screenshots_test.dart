/// Deterministic manual screenshots for the production Tasks surfaces.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; generated PNGs are
/// staging inputs for the manual media manifest and are never committed here.
library;

import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/ai/ui/image_generation/cover_art_skill_modal.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/demo/seed/demo_world_ai.dart';
import 'package:lotti/features/design_system/components/headers/tab_section_header.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/features/github/service/pull_request_service.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:lotti/features/github/ui/pull_request_row.dart';
import 'package:lotti/features/github/ui/task_pull_requests_section.dart';
import 'package:lotti/features/journal/repository/clipboard_images.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/journal/state/journal_page_scope.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/create/create_entry_action_modal.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/extended_header_modal.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details_widget.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_task_guide.dart';
import 'package:lotti/features/tasks/state/task_due_view_counts.dart';
import 'package:lotti/features/tasks/state/task_due_views_provider.dart';
import 'package:lotti/features/tasks/state/task_live_data_provider.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/features/tasks/ui/cover_art_thumbnail.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_task_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/relationship_type_selector.dart';
import 'package:lotti/features/tasks/ui/pages/task_details_page.dart';
import 'package:lotti/features/tasks/ui/pages/tasks_root_page.dart';
import 'package:lotti/features/tasks/ui/pages/tasks_tab_page.dart';
import 'package:lotti/features/tasks/ui/task_form.dart';
import 'package:lotti/features/tasks/ui/widgets/task_action_bar.dart';
import 'package:lotti/features/tasks/ui/widgets/task_page_guide.dart';
import 'package:lotti/features/tasks/util/due_date_utils.dart';
import 'package:lotti/features/tts/state/tts_audio_player.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/health_import.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/project_lookup_providers.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/link_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/relative_age_label.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../helpers/clip_story.dart';
import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/fts5_stubs.dart';
import '../../../../helpers/manual_demo_world.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/fake_journal_page_controller.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/change_set_factories.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../ai/test_utils.dart'
    show AiTestDataFactory, aiConfigRepositoryProvider;
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../../github/pull_request_fixtures.dart';
import '../../../projects/test_utils.dart';
import '../../../tts/test_utils.dart';
import '../../shown_items_stub.dart';
import '../pages/task_details_page_test_helpers.dart';

class _ManualRunningInferenceController extends InferenceStatusController {
  @override
  InferenceStatus build() => InferenceStatus.running;
}

/// Serves a fixed link list so the task's below-card entries render without a
/// Drift-level link graph behind them.
class _ManualLinkedEntriesController extends LinkedEntriesController {
  new(this._links);

  final List<EntryLink> _links;

  @override
  Future<List<EntryLink>> build() async => _links;
}

const _manualTaskAgentId = 'agent-habitat-watcher';
const _manualTaskAgentStateId = 'state-habitat-watcher';
String _t(String en, String de) =>
    clipStoryText(manualScreenshotText(en: en, de: de));

final String _manualTaskAgentName = _t('Habitat Watcher', 'Habitatwächter');

/// The proposed checklist item's title, shared by the fixture that supplies it
/// and the assertion that looks for it — the rendered row wraps this in
/// locale-specific quotation marks, so neither side may spell out the result.
final String _manualTaskAgentAddItemTitle = _t(
  'Run zero-gravity sardine feeder test',
  'Schwerelos-Futterautomaten testen',
);
final String _manualTaskAgentTldr = _t(
  'All 37 emperor penguins are accounted for. Habitat pressure held at '
      '101.3 kPa overnight; the remaining launch risk is the zero-gravity '
      'sardine feeder calibration.',
  'Alle 37 Kaiserpinguine sind vollzählig. Der Habitatdruck blieb über Nacht '
      'bei 101,3 kPa; als einziges Startrisiko bleibt die Kalibrierung des '
      'Schwerelos-Futterautomaten.',
);
final String _manualTaskAgentReport = clipStoryText(
  manualScreenshotText(
    en: '''
## Latest assessment

- Pressure seals A–F stayed stable across the night shift.
- 840 sardines are loaded; feeder calibration still blocks sign-off.
- Mission Control clearance is due before the 06:30 roll call.

## Recommended next step

Run the feeder test, attach the telemetry image, then request launch approval.
''',
    de: '''
## Aktuelle Einschätzung

- Die Druckdichtungen A–F blieben während der Nachtschicht stabil.
- 840 Sardinen sind geladen; die Futterautomat-Kalibrierung verhindert noch die Freigabe.
- Die Freigabe der Missionskontrolle muss vor dem Zählappell um 06:30 Uhr vorliegen.

## Empfohlener nächster Schritt

Führe den Automatentest aus, hänge das Telemetriebild an und fordere dann die Startfreigabe an.
''',
    fr: '''
## Dernière évaluation

- Les joints de pression A–F sont restés stables pendant l'équipe de nuit.
- 840 sardines sont chargées ; le calibrage du distributeur bloque toujours la validation.
- L'autorisation de Mission Control est attendue avant l'appel de 6 h 30.

## Prochaine étape recommandée

Lance le test du distributeur, joins l'image de télémétrie puis demande l'autorisation de lancement.
''',
    it: '''
## Ultima valutazione

- Le guarnizioni di pressione A–F sono rimaste stabili durante il turno notturno.
- Sono caricate 840 sardine; la calibrazione dell'alimentatore blocca ancora l'approvazione.
- L'autorizzazione del Controllo missione è dovuta prima dell'appello delle 06:30.

## Prossimo passo consigliato

Esegui il test dell'alimentatore, allega l'immagine della telemetria, quindi richiedi l'approvazione al lancio.
''',
    pt: '''
## Última avaliação

- As vedações de pressão A–F permaneceram estáveis durante o turno da noite.
- São carregadas 840 sardinhas; a calibração do alimentador ainda bloqueia a aprovação.
- A autorização do Controle da Missão deve ser feita antes da chamada das 06:30.

## Próxima etapa recomendada

Execute o teste do alimentador, anexe a imagem de telemetria e solicite a aprovação do lançamento.
''',
    nl: '''
## Laatste beoordeling

- De drukafdichtingen A–F bleven gedurende de nachtdienst stabiel.
- Er zijn 840 sardines geladen; de kalibratie van de voederautomaat blokkeert de vrijgave nog steeds.
- De toestemming van Mission Control is nodig vóór de telling van 06:30.

## Aanbevolen volgende stap

Voer de voedertest uit, voeg de telemetrieafbeelding toe en vraag daarna toestemming voor de lancering.
''',
  ),
);

/// The skill the AI menu offers: the photo inspection in the manual, the
/// prompt in a social clip, whose narrator hands her task to a coding agent.
final AiConfigSkill _manualOfferedSkill = demoAiSkills(
  manualDemoSeedText,
  manualDemoNow,
)[clipStoryActive ? 3 : 1];

final AiConfigModel _manualThinkingModel = manualDemoAiModels.firstWhere(
  (model) => model.id == manualWaddleCommandModelId,
);
final AiConfigInferenceProvider _manualThinkingProvider = manualDemoAiProviders
    .firstWhere(
      (provider) => provider.id == manualMissionControlProviderId,
    );
final _manualResolvedProfile = ResolvedProfile(
  thinkingModelId: _manualThinkingModel.providerModelId,
  thinkingProvider: _manualThinkingProvider,
  thinkingModel: _manualThinkingModel,
);
final _manualResolvedAgentSetup = ResolvedAgentSetup(
  status: AgentSetupResolutionStatus.resolved,
  profile: _manualResolvedProfile,
  source: AgentSetupResolutionSource.baseProfile,
  setupOrigin: AgentInferenceSetupOrigin.user,
);
final AgentTemplateEntity _manualTaskAgentTemplate =
    AgentDomainEntity.agentTemplate(
      id: 'template-habitat-watcher',
      agentId: 'template-habitat-watcher',
      displayName: _manualTaskAgentName,
      kind: AgentTemplateKind.taskAgent,
      modelId: manualWaddleCommandModelId,
      categoryIds: const {manualDemoCategoryId},
      createdAt: manualDemoNow.subtract(const Duration(days: 14)),
      updatedAt: manualDemoNow.subtract(const Duration(days: 2)),
      vectorClock: null,
    ) as AgentTemplateEntity;

/// The fixture report as the agent now writes it: one section per heading,
/// a list as points and a paragraph as text. Derived from the localized
/// Markdown above so every manual locale keeps its translation.
List<AgentReportSection> _sectionsFrom(String markdown) => [
  for (final block in markdown.split(RegExp('^## ', multiLine: true)))
    if (block.trim().isNotEmpty)
      () {
        final lines = block.trim().split('\n');
        final body = [
          for (final line in lines.skip(1))
            if (line.trim().isNotEmpty) line.trim(),
        ];
        return body.every((line) => line.startsWith('- '))
            ? AgentReportSection(
                kind: AgentReportSectionKind.points,
                title: lines.first.trim(),
                items: [
                  for (final line in body)
                    AgentReportSectionItem(text: line.substring(2)),
                ],
              )
            : AgentReportSection(
                kind: AgentReportSectionKind.text,
                title: lines.first.trim(),
                text: body.join(' '),
              );
      }(),
];

final AgentReportEntity _manualAgentReport = makeTestReport(
  id: 'report-habitat-watcher',
  agentId: _manualTaskAgentId,
  createdAt: manualDemoNow.subtract(const Duration(minutes: 4)),
  tldr: _manualTaskAgentTldr,
  content: _manualTaskAgentReport,
  sections: _sectionsFrom(_manualTaskAgentReport),
  oneLiner: _t(
    'Habitat stable; zero-gravity sardine feeder blocks sign-off.',
    'Habitat stabil; der Schwerelos-Futterautomat verhindert die Freigabe.',
  ),
  provenance: ReportInferenceProvenance(
    runKey: 'run-habitat-night-watch',
    threadId: 'thread-project-waddle-habitat',
    executor: InferenceRouteSnapshot.fromResolvedProfile(
      _manualResolvedProfile,
    ),
    finalContentAuthor: ReportContentAuthor.executor,
  ).toReportMap(),
);

AgentIdentityEntity _manualTaskAgentIdentity({
  required bool automaticUpdates,
}) => makeTestIdentity(
  id: _manualTaskAgentId,
  agentId: _manualTaskAgentId,
  displayName: _manualTaskAgentName,
  currentStateId: _manualTaskAgentStateId,
  createdAt: manualDemoNow.subtract(const Duration(days: 14)),
  updatedAt: manualDemoNow.subtract(const Duration(minutes: 3)),
  config: AgentConfig(
    automaticUpdatesEnabled: automaticUpdates,
    inferenceSetup: const AgentInferenceSetup(
      mode: AgentInferenceSetupMode.configured,
      origin: AgentInferenceSetupOrigin.user,
      baseProfileId: manualProjectWaddleProfileId,
    ),
  ),
);

AgentStateEntity _manualTaskAgentState({required bool automaticUpdates}) =>
    makeTestState(
      id: _manualTaskAgentStateId,
      agentId: _manualTaskAgentId,
      updatedAt: manualDemoNow,
      lastWakeAt: manualDemoNow.subtract(const Duration(minutes: 4)),
    ).copyWith(
      reportStaleAt: automaticUpdates
          ? null
          : manualDemoNow.subtract(const Duration(minutes: 1)),
      reportFreshAt: automaticUpdates
          ? manualDemoNow.subtract(const Duration(minutes: 4))
          : manualDemoNow.subtract(const Duration(minutes: 5)),
    );

List<PendingSuggestion> _manualTaskAgentSuggestions() {
  final changeSet = makeTestChangeSet(
    id: 'changes-habitat-launch-readiness',
    agentId: _manualTaskAgentId,
    taskId: manualOrbitalHabitatTaskId,
    threadId: 'thread-project-waddle-habitat',
    runKey: 'run-habitat-night-watch',
    createdAt: manualDemoNow.subtract(const Duration(minutes: 3)),
    items: [
      ChangeItem(
        toolName: 'add_checklist_item',
        args: {'title': _manualTaskAgentAddItemTitle},
        humanSummary: _t(
          'Add: "Run zero-gravity sardine feeder test"',
          'Hinzufügen: "Schwerelos-Futterautomaten testen"',
        ),
      ),
      ChangeItem(
        toolName: 'update_task_estimate',
        args: {'minutes': 75},
        humanSummary: _t(
          'Estimate: 45m → 1h 15m',
          'Schätzung: 45 Min. → 1 Std. 15 Min.',
        ),
      ),
    ],
  );

  return [
    for (var index = 0; index < changeSet.items.length; index++)
      PendingSuggestion(
        changeSet: changeSet,
        itemIndex: index,
        item: changeSet.items[index],
        fingerprint: ChangeItem.fingerprint(changeSet.items[index]),
      ),
  ];
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'task manual screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture manual screenshots.',
    );
    return;
  }

  late ManualDemoWorld world;
  Directory? documentsDirectory;
  late PagingController<int, JournalEntity> pagingController;
  late FakeJournalPageController pageController;
  late ValueNotifier<String?> selectedTaskId;
  late ValueNotifier<List<String>> detailStack;
  late MockJournalRepository journalRepository;

  setUpAll(() async {
    registerAllFallbackValues();
    await loadScreenshotFonts();
  });

  setUp(() async {
    world = ManualDemoWorld.penguinLogistics(translate: manualDemoSeedText);
    final testDocumentsDirectory = Directory.systemTemp.createTempSync(
      'lotti-manual-tasks-',
    );
    documentsDirectory = testDocumentsDirectory;
    final installedMedia = await installManualDemoMedia(
      world,
      testDocumentsDirectory,
    );
    await transcodeManualDemoMediaToPng(installedMedia);

    final entitiesCache = MockEntitiesCacheService();
    final navService = MockNavService();
    final timeService = MockTimeService();
    final persistenceLogic = MockPersistenceLogic();
    final userActivityService = MockUserActivityService();
    final editorStateService = MockEditorStateService();
    final fts5Db = MockFts5Db();
    journalRepository = MockJournalRepository();

    selectedTaskId = ValueNotifier<String?>(world.orbitalHabitatTask.meta.id);
    detailStack = ValueNotifier<List<String>>(<String>[
      world.orbitalHabitatTask.meta.id,
    ]);

    when(userActivityService.updateActivity).thenReturn(null);
    when(
      () => navService.beamToNamed(any(), data: any(named: 'data')),
    ).thenReturn(null);
    when(() => navService.desktopSelectedTaskId).thenReturn(selectedTaskId);
    when(() => navService.desktopTaskDetailStack).thenReturn(detailStack);
    // The desktop task pane listens for a document opened beside the task
    // and for a review asked for by route; neither is shown here.
    when(() => navService.desktopTaskDocument).thenReturn(
      ValueNotifier<({String taskId, String documentId})?>(null),
    );
    when(() => navService.taskDocumentReviewRequest).thenReturn(
      ValueNotifier<({String taskId, String documentId, String versionId})?>(
        null,
      ),
    );
    when(() => navService.isDesktopMode).thenReturn(true);
    when(() => navService.activeRouteChanges).thenReturn(selectedTaskId);
    when(() => navService.activeRoute).thenReturn('/tasks');
    when(timeService.getStream).thenAnswer((_) => const Stream.empty());
    when(() => timeService.linkedFrom).thenReturn(null);
    when(
      () => editorStateService.getUnsavedStream(any(), any()),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => anyMatchIds(fts5Db),
    ).thenAnswer((_) async => <String>[]);
    when(
      () => journalRepository.getLinkedImagesForTask(any()),
    ).thenAnswer((_) async => world.coverImages.take(5).toList());
    when(
      () => journalRepository.getLinksFromId(any()),
    ).thenAnswer((_) async => []);
    when(
      () => journalRepository.getLinkedToEntities(
        linkedTo: any(named: 'linkedTo'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => journalRepository.getTypedLinksForTaskIds(
        {manualOrbitalHabitatTaskId},
        linkTypes: any(named: 'linkTypes'),
      ),
    ).thenAnswer(
      (_) async => [
        EntryLink.basic(
          id: 'link-habitat-feeder',
          fromId: manualOrbitalHabitatTaskId,
          toId: manualFishFeederTaskId,
          createdAt: manualDemoNow.subtract(const Duration(days: 2)),
          updatedAt: manualDemoNow.subtract(const Duration(days: 2)),
          vectorClock: null,
        ),
      ],
    );
    when(
      () => journalRepository.getJournalEntitiesByIds({manualFishFeederTaskId}),
    ).thenAnswer((_) async => [world.fishFeederTask]);

    when(() => entitiesCache.sortedCategories).thenReturn([world.category]);
    when(() => entitiesCache.sortedLabels).thenReturn(world.labels);
    when(() => entitiesCache.showPrivateEntries).thenReturn(true);
    when(
      () => entitiesCache.getCategoryById(manualDemoCategoryId),
    ).thenReturn(world.category);
    for (final label in world.labels) {
      when(() => entitiesCache.getLabelById(label.id)).thenReturn(label);
    }

    final mocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<Directory>(testDocumentsDirectory)
          ..registerSingleton<EntitiesCacheService>(entitiesCache)
          ..registerSingleton<NavService>(navService)
          ..registerSingleton<TimeService>(timeService)
          ..registerSingleton<PersistenceLogic>(persistenceLogic)
          ..registerSingleton<UserActivityService>(userActivityService)
          ..registerSingleton<EditorStateService>(editorStateService)
          ..registerSingleton<Fts5Db>(fts5Db)
          ..registerSingleton<LinkService>(MockLinkService())
          ..registerSingleton<HealthImport>(MockHealthImport());
      },
    );

    when(
      () => mocks.journalDb.journalEntityById(any()),
    ).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as String;
      // Yield a full event-loop turn rather than resolving on the next
      // microtask. A real Drift lookup always crosses a timer boundary, and
      // controllers that aggregate several of these (checklist completion
      // counts) only settle correctly when their own build future has
      // resolved first.
      await Future<void>.delayed(Duration.zero);
      return world.entityById(id);
    });
    // A checklist shows the items whose back-link names it, read in bulk
    // (readShownChecklistItems, ADR 0105), so both reads come from the world.
    final rowsById = {
      for (final entity in world.journalEntities) entity.meta.id: entity,
    };
    stubShownChecklistReads(mocks.journalDb, () => rowsById);
    when(
      () => mocks.journalDb.getCategoryById(manualDemoCategoryId),
    ).thenAnswer((_) async => world.category);
    when(
      () => mocks.journalDb.getProjectsForCategory(any()),
    ).thenAnswer((_) async => <ProjectEntry>[]);
    when(mocks.journalDb.getVisibleProjects).thenAnswer(
      (_) async => <ProjectEntry>[],
    );
    when(
      () => mocks.journalDb.getTaskEstimatesByIds(any()),
    ).thenAnswer((invocation) async {
      final ids = invocation.positionalArguments.first as Set<String>;
      return {
        for (final id in ids)
          id: world.entityById(id) is Task
              ? (world.entityById(id)! as Task).data.estimate
              : null,
      };
    });
    // The habitat task is the one fixture that has logged time, so the manual
    // screenshots show real progress ("1h 10m of 2h") instead of "0m of 2h".
    when(
      () => mocks.journalDb.getBulkLinkedTimeSpans(any()),
    ).thenAnswer((invocation) async {
      final fromIds = invocation.positionalArguments.first as Set<String>;
      final record = world.habitatTimeRecord;
      return {
        for (final id in fromIds)
          id: id == manualOrbitalHabitatTaskId
              ? <LinkedEntityTimeSpan>[
                  (
                    id: record.meta.id,
                    dateFrom: record.meta.dateFrom,
                    dateTo: record.meta.dateTo,
                  ),
                ]
              : <LinkedEntityTimeSpan>[],
      };
    });
    when(
      () => mocks.journalDb.getLinkedEntities(any()),
    ).thenAnswer((invocation) async {
      final linkedFrom = invocation.positionalArguments.first as String;
      return linkedFrom == manualOrbitalHabitatTaskId
          ? <JournalEntity>[world.habitatTimeRecord]
          : <JournalEntity>[];
    });
    when(mocks.journalDb.watchConfigFlags).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(
      () => mocks.journalDb.getTasks(
        starredStatuses: any(named: 'starredStatuses'),
        taskStatuses: any(named: 'taskStatuses'),
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => world.taskBrowseTasks);

    pagingController =
        PagingController<int, JournalEntity>(
            getNextPageKey: (_) => null,
            fetchPage: (_) async => const <JournalEntity>[],
          )
          ..value = PagingState<int, JournalEntity>(
            pages: [world.taskBrowseTasks],
            keys: const [0],
            hasNextPage: false,
          );
    pageController = FakeJournalPageController(
      JournalPageState(
        showTasks: true,
        pagingController: pagingController,
        taskStatuses: const ['OPEN', 'IN PROGRESS', 'GROOMED'],
        selectedTaskStatuses: const {'OPEN', 'IN PROGRESS', 'GROOMED'},
        selectedEntryTypes: const ['Task'],
        sortOption: TaskSortOption.byDueDate,
      ),
    );
  });

  tearDown(() async {
    pagingController.dispose();
    selectedTaskId.dispose();
    detailStack.dispose();
    await tearDownTestGetIt();
    final testDocumentsDirectory = documentsDirectory;
    documentsDirectory = null;
    if (testDocumentsDirectory?.existsSync() ?? false) {
      testDocumentsDirectory!.deleteSync(recursive: true);
    }
  });

  for (final device in [proDevice, desktopDevice]) {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final viewport = device.isPhone ? 'mobile' : 'desktop';
      final theme = brightness.name;

      testWidgets('$viewport task workspace — $theme', (tester) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: const TasksRootPage(),
        );

        expect(find.byType(TasksTabPage), findsOneWidget);
        expect(
          find.text(
            _t(
              'Inspect orbital penguin habitat',
              'Pinguin-Habitat im Orbit inspizieren',
            ),
          ),
          findsAtLeastNWidgets(1),
        );
        expect(find.byType(CoverArtThumbnail), findsAtLeastNWidgets(3));
        expect(
          tester
              .widgetList<CoverArtThumbnail>(find.byType(CoverArtThumbnail))
              .map((thumbnail) => thumbnail.imageId)
              .toSet(),
          containsAll(<String>{
            manualHabitatCoverImageId,
            manualFishFeederCoverImageId,
            manualSardineCargoCoverImageId,
          }),
        );
        expect(
          find.descendant(
            of: find.byType(CoverArtThumbnail),
            matching: find.byType(Image),
          ),
          findsAtLeastNWidgets(3),
        );
        if (!device.isPhone) {
          expect(find.byType(TaskDetailsPage), findsOneWidget);
        }
        await captureScreenshot(
          tester,
          'task_workspace_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task detail — $theme', (tester) async {
        // Desktop never shows the task detail full-bleed: it lives in the
        // right pane of [TasksRootPage]. Capturing the page standalone at
        // 1440pt made the 16:9 cover art 810pt tall and pushed the entire
        // record off screen, so the manual's lead screenshot was nothing but
        // cover art. Capture the real layout instead, scrolled so the record
        // — not the artwork — is what the reader sees.
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: device.isPhone
              ? TaskDetailsPage(taskId: world.orbitalHabitatTask.meta.id)
              : const TasksRootPage(),
        );
        if (!device.isPhone) {
          await _focusTaskDetailBody(tester);
        }

        expect(find.byType(TaskDetailsPage), findsOneWidget);
        final title = _t(
          'Inspect orbital penguin habitat',
          'Pinguin-Habitat im Orbit inspizieren',
        );
        expect(find.text(title), findsWidgets);
        expect(find.text(_manualTaskAgentName), findsOneWidget);
        // The record itself has to be on screen, not merely in the tree.
        _expectVisible(tester, device, find.text(title).last);
        // The AI summary leads the page right below the header, so the
        // agent's card is part of the fold on every viewport.
        _expectVisible(tester, device, find.text(_manualTaskAgentName));
        // The phone capture is intentionally anchored on the page header and
        // AI summary; the checklist and linked-task rows sit below its
        // viewport. The desktop capture scrolls the whole task form into
        // view and therefore proves the checklist, its item, and both AI
        // subtitle surfaces in one frame.
        if (!device.isPhone) {
          _expectVisible(
            tester,
            device,
            find.text(
              _t('Pre-launch checks', 'Checks vor dem Start'),
            ),
          );
          _expectVisible(
            tester,
            device,
            find
                .text(
                  _t(
                    'Pressure stable · 37 penguins accounted for',
                    'Druck stabil · 37 Pinguine vollzählig',
                  ),
                )
                .last,
          );
          _expectVisible(
            tester,
            device,
            find
                .text(
                  _t(
                    'Feeder calibration blocks the habitat demo',
                    'Futterautomat-Kalibrierung blockiert die Habitat-Demo',
                  ),
                )
                .last,
          );
        } else {
          // Still in the tree on the phone — just below the fold.
          expect(
            find.text(
              _t('Pre-launch checks', 'Checks vor dem Start'),
              skipOffstage: false,
            ),
            findsOneWidget,
          );
        }
        await captureScreenshot(
          tester,
          'task_detail_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task agent collapsed — $theme', (tester) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: TaskDetailsPage(
            taskId: world.orbitalHabitatTask.meta.id,
          ),
        );

        await _focusTaskAgentCard(tester, device: device);
        final messages = AppLocalizations.of(
          tester.element(find.byType(TaskDetailsPage)),
        )!;
        expect(
          find.text(messages.aiCardTitle),
          findsOneWidget,
        );
        expect(find.text(_manualTaskAgentName), findsOneWidget);
        expect(find.text(_manualTaskAgentTldr), findsOneWidget);
        // The card is a reading surface: the automatic-updates switch and the
        // model route are in the agent internals panel, and a current summary
        // is not even told it is current.
        expect(
          find.text(messages.taskAgentAutomaticUpdatesLabel),
          findsNothing,
        );
        expect(
          find.textContaining(_t('Waddle Command 70B', 'Watschelkommando 70B')),
          findsNothing,
        );
        expect(find.text(messages.taskAgentStatusUpToDate), findsNothing);
        expect(find.text(messages.aiCardReadMore), findsOneWidget);
        await captureScreenshot(
          tester,
          'task_agent_collapsed_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      // A clip asks for a coding prompt out loud: the agent proposes the
      // document on its card, with the writing skill and the model to
      // confirm, and the written prompt then sits among the task's documents.
      if (clipStoryActive && device.isPhone) {
        testWidgets('$viewport clip task document proposal — $theme', (
          tester,
        ) async {
          await _pumpTaskSurface(
            tester,
            device: device,
            brightness: brightness,
            world: world,
            pageController: pageController,
            journalRepository: journalRepository,
            suggestions: [_clipDocumentProposal()],
            extraOverrides: _clipDocumentWritingOverrides(
              world.orbitalHabitatTask.meta.id,
            ),
            surface: TaskDetailsPage(
              taskId: world.orbitalHabitatTask.meta.id,
            ),
          );
          final messages = AppLocalizations.of(
            tester.element(find.byType(TaskDetailsPage)),
          )!;
          final generate = find.text(messages.documentProposalGenerate);
          await tester.scrollUntilVisible(
            generate,
            240,
            scrollable: find.byType(Scrollable).first,
          );
          await settleFrames(tester, 6);
          // The card whole, clear of the page's bottom bar.
          final scrollable = find.byType(Scrollable).first;
          final position = tester.state<ScrollableState>(scrollable).position;
          position.jumpTo(
            (position.pixels + tester.getTopLeft(generate).dy - 560).clamp(
              position.minScrollExtent,
              position.maxScrollExtent,
            ),
          );
          await settleFrames(tester, 6);
          expect(find.text(_clipPromptTitle), findsOneWidget);
          // The writing skill the agent chose, by the name its field shows.
          expect(
            find.text(messages.documentSkillDefaultCodingName),
            findsOneWidget,
          );
          expect(find.textContaining(_clipPromptModel.name), findsOneWidget);
          expect(generate, findsOneWidget);
          await captureScreenshot(
            tester,
            'task_document_proposal_${viewport}_$theme',
            subdir: 'manual',
          );
        });

        testWidgets('$viewport clip task document written — $theme', (
          tester,
        ) async {
          final taskId = world.orbitalHabitatTask.meta.id;
          await _pumpTaskSurface(
            tester,
            device: device,
            brightness: brightness,
            world: world,
            pageController: pageController,
            journalRepository: journalRepository,
            documents: true,
            extraOverrides: _clipWrittenPromptOverrides(taskId),
            surface: TaskDetailsPage(taskId: taskId),
          );
          final section = find.byType(TaskDocumentsSection);
          final scrollable = find.byType(Scrollable).first;
          await tester.scrollUntilVisible(section, 420, scrollable: scrollable);
          await settleFrames(tester, 6);
          final position = tester.state<ScrollableState>(scrollable).position;
          position.jumpTo(
            (position.pixels + tester.getTopLeft(section).dy - 440).clamp(
              position.minScrollExtent,
              position.maxScrollExtent,
            ),
          );
          await settleFrames(tester, 6);
          expect(
            find.descendant(of: section, matching: find.text(_clipPromptTitle)),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: section,
              matching: find.text(_clipPromptOneLiner),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: section,
              matching: find.byIcon(LottiIcons.aiSpark),
            ),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'task_document_written_${viewport}_$theme',
            subdir: 'manual',
          );
        });
      }

      // A clip follows the pull request its coding agent opened: on the
      // task's own page, while its checks run, once they passed, and merged.
      if (clipStoryActive && device.isPhone) {
        for (final MapEntry(key: state, value: snapshot)
            in _clipPullRequestStates.entries) {
          testWidgets('$viewport clip task pull request $state — $theme', (
            tester,
          ) async {
            final taskId = world.orbitalHabitatTask.meta.id;
            registerFallbackValue(prEntry(clock: {'a': 1}));
            final service = MockPullRequestService();
            when(() => service.refresh(any())).thenAnswer(
              (_) async => PullRequestRefreshed(snapshot),
            );
            await _pumpTaskSurface(
              tester,
              device: device,
              brightness: brightness,
              world: world,
              pageController: pageController,
              journalRepository: journalRepository,
              surface: TaskDetailsPage(taskId: taskId),
              // The prompt its coding agent was given stays among the task's
              // documents, below the pull request it led to.
              documents: true,
              extraOverrides: [
                ..._clipWrittenPromptOverrides(taskId),
                taskPullRequestsProvider(taskId).overrideWithValue([
                  prEntry(clock: {'a': 1}, snapshot: snapshot),
                ]),
                pullRequestServiceProvider.overrideWithValue(service),
                pullRequestHoldersProvider.overrideWith(
                  (ref, pr) => Stream.value(const <String>{}),
                ),
              ],
            );
            // The row ages its states by `clock`, and scrolling it into view
            // refreshes and rebuilds it: the capture time holds until the
            // picture is taken.
            await withClock(Clock.fixed(manualDemoNow), () async {
              final section = find.byType(TaskPullRequestsSection);
              final scrollable = find.byType(Scrollable).first;
              await tester.scrollUntilVisible(
                section,
                420,
                scrollable: scrollable,
              );
              await settleFrames(tester, 6);
              // The card at one height in every state, so the clip's picture
              // holds still while the pull request's status changes.
              final position = tester
                  .state<ScrollableState>(scrollable)
                  .position;
              position.jumpTo(
                (position.pixels + tester.getTopLeft(section).dy - 440).clamp(
                  position.minScrollExtent,
                  position.maxScrollExtent,
                ),
              );
              await settleFrames(tester, 6);
              // Each state's own words, at the age the capture time gives it:
              // three pictures of one state would pass a bare row check.
              final messages = AppLocalizations.of(
                tester.element(find.byType(PullRequestRow)),
              )!;
              final shown = switch (state) {
                'running' => [
                  messages.githubStatusOpen,
                  messages.githubChecksProgress(7, 12),
                ],
                'passed' => [
                  messages.githubStatusOpen,
                  messages.githubChecksPassing,
                ],
                _ => [messages.githubStatusMerged],
              };
              for (final words in {
                messages.githubStatusOpen,
                messages.githubStatusMerged,
                messages.githubChecksProgress(7, 12),
                messages.githubChecksPassing,
              }) {
                expect(
                  find.descendant(
                    of: find.byType(PullRequestRow),
                    matching: find.textContaining(words, findRichText: true),
                  ),
                  shown.contains(words) ? findsOneWidget : findsNothing,
                  reason: '$state: $words',
                );
              }
              expect(
                find.descendant(
                  of: find.byType(PullRequestRow),
                  matching: find.textContaining(
                    relativeAgeOrDateLabel(
                      messages,
                      at: pullRequestStateTime(snapshot)!,
                      now: manualDemoNow,
                      withWeekday: true,
                    ),
                    findRichText: true,
                  ),
                ),
                findsOneWidget,
              );
              await captureScreenshot(
                tester,
                'task_pull_request_${state}_${viewport}_$theme',
                subdir: 'manual',
              );
            });
          });
        }
      }

      testWidgets('$viewport task agent expanded — $theme', (tester) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: TaskDetailsPage(
            taskId: world.orbitalHabitatTask.meta.id,
          ),
        );

        await _focusTaskAgentCard(tester, device: device);
        final messages = AppLocalizations.of(
          tester.element(find.byType(TaskDetailsPage)),
        )!;
        await tester.tap(
          find.byKey(const ValueKey('taskAgentReportDisclosure')),
        );
        await settleFrames(tester, 8);
        await _focusTaskAgentCard(tester, device: device);
        expect(
          find.text(_t('Latest assessment', 'Aktuelle Einschätzung')),
          findsOneWidget,
        );
        expect(
          find.text(
            _t('Recommended next step', 'Empfohlener nächster Schritt'),
          ),
          findsOneWidget,
        );
        expect(
          find.text(messages.aiInternalsTitle),
          findsOneWidget,
        );
        expect(find.text(messages.aiCardShowLess), findsOneWidget);
        if (clipStoryActive) {
          // A clip's narrator says what has been ticked off, so its
          // checklist shows every item, the done ones among them.
          await tester.tap(find.text(messages.taskStatusAll));
          await settleFrames(tester, 8);
        }
        await captureScreenshot(
          tester,
          'task_agent_expanded_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task agent suggestions — $theme', (tester) async {
        final captureDevice = device.isPhone ? proMaxDevice : device;
        await _pumpTaskSurface(
          tester,
          device: captureDevice,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          showAgentSuggestions: true,
          surface: TaskDetailsPage(
            taskId: world.orbitalHabitatTask.meta.id,
          ),
        );

        await _focusTaskAgentCard(tester, device: captureDevice);
        await _focusTaskAgentSuggestions(tester, device: captureDevice);
        final messages = AppLocalizations.of(
          tester.element(find.byType(TaskDetailsPage)),
        )!;
        expect(
          find.text(messages.changeSetCardTitle),
          findsOneWidget,
        );
        expect(find.text(messages.changeSetPendingCount(2)), findsOneWidget);
        // Both proposal rows are composed from the tool's arguments at render
        // time now, so the persisted English summaries on the fixture are no
        // longer what a reader sees.
        //
        // Match the item's title alone. The row drops the leading kind label
        // its chip already shows and re-adds it as `Add · `, so the localized
        // template never appears whole; and the quotation marks around the
        // title are locale-specific („…“ in German and Czech), which is what
        // made the previous ASCII-quoted literal an English-only assertion.
        expect(
          find.textContaining(_manualTaskAgentAddItemTitle),
          findsOneWidget,
        );
        expect(
          find.textContaining(messages.agentSummarySetEstimate(75)),
          findsOneWidget,
        );
        expect(find.text(messages.changeSetConfirmAll), findsOneWidget);
        await captureScreenshot(
          tester,
          'task_agent_suggestions_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task agent manual updates — $theme', (
        tester,
      ) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          automaticUpdates: false,
          surface: TaskDetailsPage(
            taskId: world.orbitalHabitatTask.meta.id,
          ),
        );

        await _focusTaskAgentCard(tester, device: device);
        final messages = AppLocalizations.of(
          tester.element(find.byType(TaskDetailsPage)),
        )!;
        // The automation row shows the short status word next to the stale
        // glyph; the long outdated sentence lives in the glyph's tooltip.
        expect(
          find.text(messages.taskAgentStatusOutOfDate),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('taskAgentStaleGlyph')),
          findsOneWidget,
        );
        // The automation row keeps the worded Update-now button on every
        // viewport; the icon-only phone variant no longer exists.
        expect(
          find.byKey(const ValueKey('taskAgentWakeButton')),
          findsOneWidget,
        );
        expect(find.text(messages.taskAgentUpdateNow), findsOneWidget);
        await captureScreenshot(
          tester,
          'task_agent_manual_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task filters — $theme', (tester) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: const TasksRootPage(),
        );

        await tester.tap(find.byKey(tabSectionHeaderFiltersKey));
        await settleFrames(tester, 6);
        final messages = AppLocalizations.of(
          tester.element(find.byType(TasksRootPage)),
        )!;
        expect(
          find.text(messages.tasksFilterTitle),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey('design-system-task-filter-priority-p1'),
          ),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'task_filters_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task AI skills — $theme', (tester) async {
        final habitatImage = world.coverImages.firstWhere(
          (image) => image.id == manualHabitatCoverImageId,
        );
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: Scaffold(
            body: SingleChildScrollView(
              child: EntryDetailsWidget(
                itemId: habitatImage.id,
                linkedFrom: world.orbitalHabitatTask,
                showAiEntry: true,
                showTaskDetails: true,
              ),
            ),
          ),
        );

        await tester.tap(find.byIcon(LottiIcons.assistant));
        await settleFrames(tester, 6);
        final messages = AppLocalizations.of(
          tester.element(find.byType(EntryDetailsWidget)),
        )!;
        expect(find.text(messages.aiAssistantTitle), findsOneWidget);
        expect(find.text(messages.skillsSectionTitle), findsOneWidget);
        expect(find.text(_manualOfferedSkill.name), findsOneWidget);
        expect(
          find.textContaining(_manualOfferedSkill.description!),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'ai_skills_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task create menu — $theme', (tester) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: TaskDetailsPage(
            taskId: world.orbitalHabitatTask.meta.id,
          ),
        );

        final context = tester.element(find.byType(TaskDetailsPage));
        unawaited(
          CreateEntryModal.show(
            context: context,
            linkedFromId: world.orbitalHabitatTask.id,
            categoryId: manualDemoCategoryId,
          ),
        );
        await settleFrames(tester, 8);
        final messages = AppLocalizations.of(context)!;
        // findsWidgets, not findsOneWidget: on a wide bar the labeled Add
        // trigger says the same word as the sheet's title — deliberately.
        expect(find.text(messages.createEntryTitle), findsWidgets);
        expect(find.text(messages.taskFirstRunAddChecklist), findsOneWidget);
        expect(find.text(messages.taskFirstRunRecordAudio), findsOneWidget);
        // No Timer row on a task host: the bar's Track time pill is that
        // same action under its own name.
        expect(find.text(messages.addActionAddTimer), findsNothing);
        expect(find.text(messages.addActionCreateLinkedTask), findsOneWidget);
        await captureScreenshot(
          tester,
          'create_entry_task_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task menu, image on clipboard — $theme', (
        tester,
      ) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: TaskDetailsPage(
            taskId: world.orbitalHabitatTask.meta.id,
          ),
          clipboardHasImage: true,
        );

        final context = tester.element(find.byType(TaskDetailsPage));
        unawaited(
          ExtendedHeaderModal.show(
            context: context,
            entryId: world.orbitalHabitatTask.meta.id,
            linkedFromId: null,
            link: null,
            inLinkedEntries: false,
          ),
        );
        await settleFrames(tester, 8);
        final messages = AppLocalizations.of(context)!;
        expect(find.text(messages.entryActions), findsOneWidget);
        expect(
          find.text(messages.coverArtPasteFromClipboard),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'task_menu_clipboard_image_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task cover art — $theme', (tester) async {
        late WidgetRef parentRef;
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          imageGenerationRunning: true,
          surface: Consumer(
            builder: (context, ref, child) {
              parentRef = ref;
              return TaskDetailsPage(
                taskId: world.orbitalHabitatTask.meta.id,
              );
            },
          ),
        );

        final context = tester.element(find.byType(TaskDetailsPage));
        Future<void> openCoverArtModal() async {
          unawaited(
            CoverArtSkillModal.show(
              context: context,
              entityId: world.orbitalHabitatTask.id,
              skillId: 'skill-waddle-cover-art',
              linkedTaskId: world.orbitalHabitatTask.id,
              ref: parentRef,
            ),
          );
          await settleFrames(tester, 10);
        }

        final modalImages = find.descendant(
          of: find.byType(CoverArtSkillModal),
          matching: find.byType(Image),
        );
        final referenceGrid = find.descendant(
          of: find.byType(CoverArtSkillModal),
          matching: find.byType(GridView),
        );

        // Each tile decodes through a CoverResizeImage sized by its own
        // layout, and the headless engine never finishes that resized decode
        // on its own. Open the modal once to learn the exact providers, seed
        // the image cache with them, then reopen so the tiles resolve from
        // the cache and the five thumbnails paint.
        await openCoverArtModal();
        expect(modalImages, findsNWidgets(5));
        await seedCoverResizeImages(tester, modalImages);
        Navigator.of(tester.element(find.byType(CoverArtSkillModal))).pop();
        await settleFrames(tester, 10);
        expect(find.byType(CoverArtSkillModal), findsNothing);
        await openCoverArtModal();

        final messages = AppLocalizations.of(
          tester.element(find.byType(TaskDetailsPage)),
        )!;
        expect(
          find.text(messages.referenceImageSelectionTitle),
          findsOneWidget,
        );
        expect(modalImages, findsNWidgets(5));
        expect(referenceGrid, findsOneWidget);
        expect(tester.getSize(referenceGrid).height, greaterThan(200));
        final decodedThumbnails = tester
            .widgetList<RawImage>(
              find.descendant(
                of: referenceGrid,
                matching: find.byType(RawImage),
              ),
            )
            .where((rawImage) => rawImage.image != null);
        expect(decodedThumbnails, hasLength(5));
        await captureScreenshot(
          tester,
          'task_cover_references_${viewport}_$theme',
          subdir: 'manual',
        );

        await tester.tap(find.text(messages.referenceImageContinue));
        await settleFrames(tester, 8);
        await tester.pump(const Duration(milliseconds: 720));
        expect(
          find.text(messages.imageGenerationGenerating),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'task_cover_generating_${viewport}_$theme',
          subdir: 'manual',
        );
      });

      testWidgets('$viewport task link picker — $theme', (tester) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: TaskDetailsPage(
            taskId: world.orbitalHabitatTask.meta.id,
          ),
        );

        final context = tester.element(find.byType(TaskDetailsPage));
        unawaited(
          LinkTaskModal.show(
            context: context,
            currentTaskId: world.orbitalHabitatTask.id,
            existingRelations: {
              ExistingRelation(
                taskId: world.fishFeederTask.id,
                relation: const DirectedRelation(EntryLinkType.basic),
              ),
            },
          ),
        );
        await settleFrames(tester, 30);
        final messages = AppLocalizations.of(
          tester.element(find.byType(TaskDetailsPage)),
        )!;
        // Match the modal's route heading rather than every visible copy of
        // the localized text. Some catalogs intentionally use the same copy
        // for the underlying trigger and the sheet title.
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Semantics &&
                widget.properties.header == true &&
                widget.properties.label == messages.linkExistingTaskTitle,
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
        expect(
          find.text(
            _t(
              'Ask Legal whether a penguin is a passenger',
              'Rechtsabteilung fragen, ob ein Pinguin Passagier ist',
            ),
          ),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'task_link_picker_${viewport}_$theme',
          subdir: 'manual',
        );
      });
    }
  }

  // The last step of onboarding happens here, on the real task page: the
  // blank task it makes in the first chosen area, with the guide on it, and
  // the same page once the words have come back as a task.
  for (final device in [miniDevice, desktopDevice]) {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final viewport = device.isPhone ? 'mobile' : 'desktop';
      final theme = brightness.name;

      Future<void> pumpGuidedTask(WidgetTester tester, Task task) async {
        await _pumpTaskSurface(
          tester,
          device: device,
          brightness: brightness,
          world: world,
          pageController: pageController,
          journalRepository: journalRepository,
          surface: TaskDetailsPage(taskId: task.meta.id),
          extraOverrides: [
            // One outfit across every capture.
            companionOutfitSeedProvider.overrideWithValue(7),
            if (world.entityById(task.meta.id) == null) ...[
              createEntryControllerOverride(task),
              // A task nobody has spoken into has no agent tagline yet.
              taskOneLinerProvider(task.meta.id).overrideWith(
                (ref) async => null,
              ),
              // Its area's default agent is on it, waiting for content, as
              // onboarding leaves it.
              taskAgentProvider(task.meta.id).overrideWith(
                (ref) async => makeTestIdentity(
                  id: 'onboarding-first-task-agent',
                  agentId: 'onboarding-first-task-agent',
                  displayName: _manualTaskAgentName,
                  createdAt: manualDemoNow,
                  updatedAt: manualDemoNow,
                ),
              ),
              linkedEntriesControllerProvider(task.meta.id).overrideWith(
                () => _ManualLinkedEntriesController(const <EntryLink>[]),
              ),
            ],
          ],
        );
        showOnboardingTaskGuide(
          ProviderScope.containerOf(
            tester.element(find.byType(TaskDetailsPage)),
          ).read(taskPageGuideProvider.notifier),
          taskId: task.meta.id,
        );
        await settleFrames(tester, 12);
        expect(find.byType(OnboardingTaskGuide), findsOneWidget);
      }

      testWidgets('$viewport onboarding first task — $theme', (tester) async {
        final blank = world.sardineCargoTask;
        await pumpGuidedTask(
          tester,
          blank.copyWith(
            meta: blank.meta.copyWith(
              id: 'onboarding-first-task',
              labelIds: null,
            ),
            data: blank.data.copyWith(
              title: '',
              checklistIds: const [],
              due: null,
              estimate: Duration.zero,
              coverArtId: null,
              status: taskStatusFromString(''),
              statusHistory: const [],
              priority: TaskPriority.p2Medium,
            ),
            entryText: null,
          ),
        );

        final messages = AppLocalizations.of(
          tester.element(find.byType(TaskDetailsPage)),
        )!;
        expect(
          find.text(messages.onboardingTaskGuideInviteTitle),
          findsOneWidget,
        );
        // What she points at is the page's own microphone. With the agent
        // on the task, the first-run rows stand down.
        expect(find.byKey(TaskActionBar.audioKey), findsOneWidget);
        expect(find.text(messages.taskFirstRunRecordAudio), findsNothing);
        await captureScreenshot(
          tester,
          'onboarding_first_task_${viewport}_$theme',
          subdir: 'onboarding',
        );
      });

      testWidgets('$viewport onboarding task created — $theme', (tester) async {
        await pumpGuidedTask(tester, world.sardineCargoTask);

        final messages = AppLocalizations.of(
          tester.element(find.byType(TaskDetailsPage)),
        )!;
        expect(
          find.text(messages.onboardingFirstTaskCreatedTitle),
          findsOneWidget,
        );
        expect(find.text(messages.onboardingTaskGuideDismiss), findsOneWidget);
        await captureScreenshot(
          tester,
          'onboarding_task_created_${viewport}_$theme',
          subdir: 'onboarding',
        );
      });
    }
  }
}

/// How many of the world's open tasks are overdue / due today at
/// [manualDemoNow] — the numbers the smart views above the list show.
TaskDueViewCounts _manualDueViewCounts(ManualDemoWorld world) {
  final urgencies = [
    for (final task in world.taskBrowseTasks)
      if (task.data.status is! TaskDone && task.data.status is! TaskRejected)
        getDueDateStatus(
          dueDate: task.data.due,
          referenceDate: manualDemoNow,
        ).urgency,
  ];
  return TaskDueViewCounts(
    overdue: urgencies.where((u) => u == DueDateUrgency.overdue).length,
    dueToday: urgencies.where((u) => u == DueDateUrgency.dueToday).length,
  );
}

/// The project a clip's story puts its task in, or the label of a task with
/// none when the story names no project.
final String _clipProject = clipStoryText('No project');

/// The coding prompt a clip asks for out loud: its title, what the agent was
/// asked to write, and what the written prompt says of itself.
final String _clipPromptTitle = clipStoryText(
  'Coding prompt: Habitat roll-call export',
);
final String _clipPromptRequest = clipStoryText(
  'Write a coding prompt for exporting the morning roll-call as a CSV the '
  'ground crew can open, with one row per penguin.',
);
final String _clipPromptOneLiner = clipStoryText(
  'Instructions for a coding agent: export the morning roll-call as a CSV, '
  'one row per penguin, and leave the radio summary as it is.',
);

final AiConfigInferenceProvider _clipPromptProvider =
    AiTestDataFactory.createTestProvider(
      id: 'clip-provider',
      name: 'Mistral',
      type: InferenceProviderType.mistral,
    );

final AiConfigModel _clipPromptModel = AiConfig.model(
  id: 'clip-model',
  name: 'Mistral Large 4',
  providerModelId: 'mistral-large-latest',
  inferenceProviderId: 'clip-provider',
  createdAt: manualDemoNow,
  inputModalities: const [Modality.text],
  outputModalities: const [Modality.text],
  isReasoningModel: true,
) as AiConfigModel;

/// The agent's proposal of that document, as its card on the task shows it.
PendingSuggestion _clipDocumentProposal() {
  final item = ChangeItem(
    toolName: TaskAgentToolNames.proposeDocument,
    args: {
      'newTitle': _clipPromptTitle,
      'request': _clipPromptRequest,
      'skillId': skillPromptGenId,
      'profileId': 'clip-profile',
    },
    humanSummary: 'Write document "$_clipPromptTitle"',
  );
  final changeSet = makeTestChangeSet(
    id: 'changes-clip-document',
    agentId: _manualTaskAgentId,
    taskId: manualOrbitalHabitatTaskId,
    createdAt: manualDemoNow.subtract(const Duration(minutes: 1)),
    items: [item],
  );
  return PendingSuggestion(
    changeSet: changeSet,
    itemIndex: 0,
    item: item,
    fingerprint: ChangeItem.fingerprint(item),
  );
}

/// What the proposal's card reads: the writing skills, the model its profile
/// names, no images, and no draft saved.
List<Override> _clipDocumentWritingOverrides(String taskId) {
  final profile = AiConfig.inferenceProfile(
    id: 'clip-profile',
    name: 'Clip profile',
    createdAt: manualDemoNow,
    thinkingModelId: _clipPromptModel.id,
    thinkingHighEndModelId: _clipPromptModel.id,
  );
  final repository = MockAiConfigRepository();
  when(() => repository.getConfigById(any())).thenAnswer(
    (invocation) async => switch (invocation.positionalArguments.first) {
      'clip-profile' => profile,
      'clip-model' => _clipPromptModel,
      'clip-provider' => _clipPromptProvider,
      _ => null,
    },
  );
  when(
    () => repository.watchConfigsByType(AiConfigType.model),
  ).thenAnswer((_) => Stream.value([_clipPromptModel]));
  when(
    () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
  ).thenAnswer((_) => Stream.value([_clipPromptProvider]));
  return [
    taskDocumentImagesProvider(taskId).overrideWith((ref) async => const []),
    documentSkillsProvider.overrideWith(
      (ref) => Stream.value([
        for (final id in [documentSkillGeneralId, skillPromptGenId])
          if (findDocumentSkillDefault(id) case final skill?)
            DocumentSkill(skill: skill, defaultSkill: skill),
      ]),
    ),
    aiConfigRepositoryProvider.overrideWithValue(repository),
    subjectProfileIdProvider.overrideWith((ref, id) async => 'clip-profile'),
    taskDocumentSourceProvider.overrideWithValue(null),
    proposedDocumentOutcomeUnknownProvider.overrideWith(
      (ref, key) => Future.syncValue(false),
    ),
    proposedDocumentDraftSavedProvider.overrideWith(
      (ref, key) => Future.syncValue(false),
    ),
  ];
}

/// The task's documents holding that prompt, written.
List<Override> _clipWrittenPromptOverrides(String taskId) {
  final written = _clipPromptVersion();
  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: written.data.documentId,
    title: _clipPromptTitle,
    current: TaskDocumentVersionRef(
      id: written.meta.id,
      number: written.data.number,
      createdAt: written.meta.createdAt,
    ),
  );
  return [
    taskDocumentsProvider(taskId).overrideWith((ref) => [document]),
    taskDocumentCurrentVersionProvider((
      taskId: taskId,
      documentId: document.id,
    )).overrideWith((ref) async => written),
  ];
}

/// The prompt as the Coding prompt skill wrote it, half an hour ago.
TaskDocumentVersionEntry _clipPromptVersion() {
  final version = taskDocumentVersionEntry(
    documentId: 'clip-coding-prompt',
    author: TaskDocumentAuthor.agent,
    markdown: '# $_clipPromptTitle\n\n$_clipPromptRequest',
  );
  final at = manualDemoNow.subtract(const Duration(minutes: 30));
  return version.copyWith(
    meta: version.meta.copyWith(createdAt: at, updatedAt: at),
    data: version.data.copyWith(
      skillId: skillPromptGenId,
      oneLiner: _clipPromptOneLiner,
    ),
  );
}

/// The pull request of a clip's story as GitHub showed it at each moment the
/// clip looks at it, opened half an hour before the captures' fixed now.
final Map<String, PullRequestSnapshot> _clipPullRequestStates = () {
  final opened = manualDemoNow.toUtc().subtract(const Duration(minutes: 30));
  final open = prSnapshot(
    title: clipStoryText('Track pull requests'),
    createdAt: opened,
  ).copyWith(additions: 412, deletions: 38, changedFiles: 9);
  const passed = PullRequestChecks(
    rollup: PullRequestCheckRollup.passing,
    total: 12,
    passed: 12,
  );
  return {
    'running': open.copyWith(
      checks: const PullRequestChecks(
        rollup: PullRequestCheckRollup.pending,
        total: 12,
        passed: 7,
        pending: 5,
      ),
    ),
    'passed': open.copyWith(
      checks: passed,
      mergeability: PullRequestMergeability.clean,
    ),
    'merged': open.copyWith(
      status: PullRequestStatus.merged,
      checks: passed,
      mergedAt: opened.add(const Duration(minutes: 20)),
    ),
  };
}();

Future<void> _pumpTaskSurface(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Brightness brightness,
  required ManualDemoWorld world,
  required FakeJournalPageController pageController,
  required JournalRepository journalRepository,
  required Widget surface,
  bool automaticUpdates = true,
  bool showAgentSuggestions = false,
  bool clipboardHasImage = false,
  bool imageGenerationRunning = false,
  List<PendingSuggestion>? suggestions,
  bool documents = false,
  List<Override> extraOverrides = const [],
}) async {
  applyScreenshotDevice(tester, device);
  final tasksById = {
    for (final task in world.taskBrowseTasks) task.meta.id: task,
  };
  final taskAgentIdentity = _manualTaskAgentIdentity(
    automaticUpdates: automaticUpdates,
  );
  final taskAgentState = _manualTaskAgentState(
    automaticUpdates: automaticUpdates,
  );
  String oneLinerFor(String taskId) => switch (taskId) {
    final id when id == manualOrbitalHabitatTaskId => _t(
      'Pressure stable · 37 penguins accounted for',
      'Druck stabil · 37 Pinguine vollzählig',
    ),
    final id when id == manualFishFeederTaskId => _t(
      'Feeder calibration blocks the habitat demo',
      'Futterautomat-Kalibrierung blockiert die Habitat-Demo',
    ),
    final id when id == manualSardineCargoTaskId => _t(
      'Europa cold-chain manifest ready to reconcile',
      'Europa-Kühlkettenmanifest bereit zum Abgleich',
    ),
    _ => _t(
      'Awaiting an answer from orbital transport counsel',
      'Warte auf Antwort der orbitalen Transportrechtsberatung',
    ),
  };

  await withClock(Clock.fixed(manualDemoNow), () async {
    await primeManualDemoCoverArt(
      tester,
      documentsDirectory: getIt<Directory>(),
      world: world,
      extents: [
        48,
        96,
        144,
        216,
        // The task row's cover thumbnail, at this device's pixel ratio.
        (ControlSizes.mediaThumbnail * device.devicePixelRatio).round(),
      ],
    );
    await primeManualDemoCoverArt(
      tester,
      documentsDirectory: getIt<Directory>(),
      world: world,
      extents: [
        (device.size.width * device.devicePixelRatio).round(),
        1280,
        2048,
        3072,
      ],
      imageIds: {manualHabitatCoverImageId},
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: screenshotBoundaryKey,
        child: ProviderScope(
          overrides: withServiceOverrides([
            journalRepositoryProvider.overrideWithValue(journalRepository),
            clipboardHasImageProvider.overrideWith(
              (ref) async => clipboardHasImage,
            ),
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => pageController),
            taskAgentServiceProvider.overrideWithValue(MockTaskAgentService()),
            // A clip shows her beside the summary, with the button that
            // reads it aloud; the manual shows the card without either.
            configFlagProvider.overrideWith(
              (ref, flagName) => Stream.value(
                clipStoryActive &&
                    (flagName == enableCompanionFlag ||
                        flagName == enableAiSummaryTtsFlag ||
                        (documents && flagName == enableTaskDocumentsFlag)),
              ),
            ),
            if (clipStoryActive) ...[
              // A story that names a project puts its task in it.
              if (_clipProject != 'No project')
                projectForTaskProvider(
                  world.orbitalHabitatTask.meta.id,
                ).overrideWith(
                  (ref) async => makeTestProject(
                    id: 'clip-project',
                    title: _clipProject,
                  ),
                ),
              ...clipCompanionOverrides(),
              ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
              ttsAudioPlayerProvider.overrideWithValue(FakeTtsAudioPlayer()),
            ],
            // The smart views count the world itself, against the same
            // fixed "now" every capture renders at.
            taskDueViewCountsProvider.overrideWith(
              (ref) async => _manualDueViewCounts(world),
            ),
            taskLiveDataProvider.overrideWith(
              (ref, taskId) async => tasksById[taskId],
            ),
            taskOneLinerProvider.overrideWith(
              (ref, taskId) async => oneLinerFor(taskId),
            ),
            taskOneLinersProvider.overrideWith(
              (ref, request) async => {
                for (final taskId in request.taskIds)
                  taskId: oneLinerFor(taskId),
              },
            ),
            hasAvailableSkillsProvider((
              entityId: manualHabitatCoverImageId,
              linkedFromId: world.orbitalHabitatTask.id,
            )).overrideWith((ref) => Future.syncValue(true)),
            availableSkillsForEntityProvider((
              entityId: manualHabitatCoverImageId,
              linkedFromId: world.orbitalHabitatTask.id,
            )).overrideWith(
              (ref) => Future.syncValue([_manualOfferedSkill]),
            ),
            agentUpdateStreamProvider.overrideWith(
              (ref, agentId) => const Stream<Set<String>>.empty(),
            ),
            taskAgentProvider.overrideWith(
              (ref, taskId) async => taskId == manualOrbitalHabitatTaskId
                  ? taskAgentIdentity
                  : null,
            ),
            agentIdentityProvider.overrideWith(
              (ref, agentId) async =>
                  agentId == _manualTaskAgentId ? taskAgentIdentity : null,
            ),
            taskAgentResolvedSetupProvider.overrideWith(
              (ref, agentId) async => agentId == _manualTaskAgentId
                  ? _manualResolvedAgentSetup
                  : null,
            ),
            agentReportProvider.overrideWith(
              (ref, agentId) async =>
                  agentId == _manualTaskAgentId ? _manualAgentReport : null,
            ),
            templateForAgentProvider.overrideWith(
              (ref, agentId) async => agentId == _manualTaskAgentId
                  ? _manualTaskAgentTemplate
                  : null,
            ),
            agentIsRunningProvider.overrideWith(
              (ref, agentId) => Stream.value(false),
            ),
            agentStateProvider.overrideWith(
              (ref, agentId) async =>
                  agentId == _manualTaskAgentId ? taskAgentState : null,
            ),
            unifiedSuggestionListProvider.overrideWith(
              (ref, taskId) async => UnifiedSuggestionList(
                open:
                    suggestions ??
                    (showAgentSuggestions
                        ? _manualTaskAgentSuggestions()
                        : const []),
                activity: const [],
                agentName: _manualTaskAgentName,
              ),
            ),
            triggerSkillProvider((
              entityId: world.orbitalHabitatTask.id,
              skillId: 'skill-waddle-cover-art',
              linkedTaskId: world.orbitalHabitatTask.id,
              referenceImages: null,
              overrideModelId: null,
              geminiThinkingMode: null,
            )).overrideWith((ref) async {}),
            // The demo world records no AI attribution; without this the
            // captions under AI output read "AI attribution is unavailable."
            aiAttributionForArtifactProvider.overrideWith(
              (ref, artifact) async => null,
            ),
            // Only the cover-art capture shows a generation in flight: the
            // running status also draws the AI activity bars above the task
            // action bar, which every other capture must not show.
            if (imageGenerationRunning)
              inferenceStatusControllerProvider((
                id: world.orbitalHabitatTask.id,
                aiResponseType: AiResponseType.imageGeneration,
              )).overrideWith(_ManualRunningInferenceController.new),
            // The habitat task's below-card list: one time record, resolved
            // from memory rather than through the Drift link graph.
            linkedEntriesControllerProvider(
              manualOrbitalHabitatTaskId,
            ).overrideWith(
              () => _ManualLinkedEntriesController(<EntryLink>[
                EntryLink.basic(
                  id: 'link-habitat-time-record',
                  fromId: manualOrbitalHabitatTaskId,
                  toId: world.habitatTimeRecord.meta.id,
                  createdAt: world.habitatTimeRecord.meta.createdAt,
                  updatedAt: world.habitatTimeRecord.meta.updatedAt,
                  vectorClock: null,
                ),
              ]),
            ),
            createEntryControllerOverride(world.habitatTimeRecord),
            for (final coverImage in world.coverImages)
              createEntryControllerOverride(coverImage),
            for (final task in world.taskBrowseTasks)
              createEntryControllerOverride(task),
            ...hTaskDetailsPageOverrides(),
            ...extraOverrides,
          ]),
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
            home: surface,
          ),
        ),
      ),
    );
    await settleFrames(tester, 8);
  });
}

/// Scrolls the task detail pane so the task form sits just below a slim band
/// of cover art, leaving the record — title, chips, notes, checklist, logged
/// time — as the subject of the frame.
Future<void> _focusTaskDetailBody(WidgetTester tester) async {
  const coverBand = 70.0;
  final scrollable = find
      .descendant(
        of: find.byType(TaskDetailsPage),
        matching: find.byType(Scrollable),
      )
      .first;
  final position = tester.state<ScrollableState>(scrollable).position;
  final targetTop = tester.getTopLeft(find.byType(TaskForm)).dy;
  position.jumpTo(
    (position.pixels + targetTop - coverBand).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    ),
  );
  await settleFrames(tester, 4);
}

/// Fails when [finder]'s widget is laid out outside the captured viewport.
///
/// `find.text` matches widgets that are in the tree but scrolled far off
/// screen, which is exactly how the desktop task-detail capture silently
/// became a full-bleed cover art shot while its assertions stayed green.
void _expectVisible(
  WidgetTester tester,
  ScreenshotDevice device,
  Finder finder,
) {
  final viewport = Offset.zero & device.size;
  final rect = tester.getRect(finder);
  expect(
    rect.overlaps(viewport),
    isTrue,
    reason:
        'Expected ${finder.describeMatch(Plurality.one)} to be visible '
        'within $viewport, '
        'but it is laid out at $rect.',
  );
}

Future<void> _focusTaskAgentCard(
  WidgetTester tester, {
  required ScreenshotDevice device,
}) async {
  final messages = AppLocalizations.of(
    tester.element(find.byType(TaskDetailsPage)),
  )!;
  final summary = find.text(messages.aiCardTitle);
  final scrollable = find.byType(Scrollable).first;
  await tester.scrollUntilVisible(
    summary,
    420,
    scrollable: scrollable,
  );
  await settleFrames(tester, 6);

  final position = tester.state<ScrollableState>(scrollable).position;
  final targetTop = tester.getTopLeft(summary).dy;
  // Desktop: below the collapsed cover header, so the card title shows.
  final desiredTop = device.isPhone ? 112.0 : 88.0;
  position.jumpTo(
    (position.pixels + targetTop - desiredTop).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    ),
  );
  await settleFrames(tester, 4);
}

Future<void> _focusTaskAgentSuggestions(
  WidgetTester tester, {
  required ScreenshotDevice device,
}) async {
  final messages = AppLocalizations.of(
    tester.element(find.byType(TaskDetailsPage)),
  )!;
  final proposals = find.text(messages.changeSetCardTitle);
  final scrollable = find.byType(Scrollable).first;
  await tester.scrollUntilVisible(
    proposals,
    320,
    scrollable: scrollable,
  );
  await settleFrames(tester, 4);

  final position = tester.state<ScrollableState>(scrollable).position;
  final targetTop = tester.getTopLeft(proposals).dy;
  // Desktop: high enough that the proposal rows and Confirm all clear the
  // action bar instead of the heading sitting at the fold.
  final desiredTop = device.isPhone ? 560.0 : 300.0;
  position.jumpTo(
    (position.pixels + targetTop - desiredTop).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    ),
  );
  await settleFrames(tester, 4);
}
