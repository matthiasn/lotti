/// Deterministic manual screenshots for the production Events surfaces.
///
/// The fixtures reuse the Intergalactic Penguin Logistics artwork and extend
/// the shared world with upcoming and completed expedition events, a photo
/// timeline, operational notes, and linked tasks. Captures render
/// [EventsOverviewPage] and [EventDetailPage] directly; no Widgetbook or
/// showcase host is involved.
///
/// Opt in with an external output directory:
/// `LOTTI_SCREENSHOT_DIR=/tmp/events fvm flutter test \
///   test/features/events/ui/pages/events_manual_screenshots_test.dart`
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/demo/seed/demo_ids.dart';
import 'package:lotti/features/design_system/components/chips/active_filter_chip.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_filter_selection_modal.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/events/state/event_project_providers.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/events/state/events_controller.dart';
import 'package:lotti/features/events/state/events_overview_controller.dart';
import 'package:lotti/features/events/ui/pages/event_detail_page.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/events/ui/pages/events_overview_page.dart';
import 'package:lotti/features/events/ui/widgets/event_ai_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_detail_view.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_analysis_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_gallery.dart';
import 'package:lotti/features/events/ui/widgets/event_report_closing_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_report_sentence_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_status_picker.dart';
import 'package:lotti/features/events/ui/widgets/event_timeline.dart';
import 'package:lotti/features/events/ui/widgets/events_overview_view.dart';
import 'package:lotti/features/journal/state/linked_ai_responses_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/relationships/state/entry_people_providers.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/manual_demo_world.dart';
import '../../../../helpers/stub_audio_recorder_controller.dart';
import '../../../../helpers/target_platform.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../../projects/test_utils.dart';
import '../../../relationships/helpers/test_people.dart';

const _subdir = 'events';
final String _detailEventId = demoUuid('event-project-waddle-launch-gala');
final String _detailAgentId = demoUuid('event-agent-project-waddle-gala');
String _t(String en, String de) => manualScreenshotText(en: en, de: de);

final String _recapOneLiner = _t(
  'The habitat opened on time and the sardines arrived chilled.',
  'Das Habitat öffnete pünktlich, die Sardinen kamen gekühlt an.',
);

AppLocalizations _messages(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(EventDetailView)))!;

const ValueKey<String> _precacheKey = ValueKey<String>(
  'events-manual-precache-host',
);

class _ManualEventsOverviewController extends EventsOverviewController {
  new(this._events);

  final List<ResolvedEvent> _events;

  EventsOverviewState _snapshot({
    Set<String> categoryIds = const {},
    String query = '',
  }) => EventsOverviewState(
    events: _events
        .where(
          (event) =>
              categoryIds.isEmpty ||
              categoryIds.contains(event.event.meta.categoryId),
        )
        .where((event) => eventMatchesQuery(event.event, query))
        .toList(),
    hasMore: false,
    categoryIds: categoryIds,
    query: query,
  );

  @override
  Future<EventsOverviewState> build() async => _snapshot();

  @override
  Future<void> setQuery(String query) async {
    state = AsyncData(
      _snapshot(categoryIds: state.value?.categoryIds ?? {}, query: query),
    );
  }

  @override
  Future<void> setCategoryIds(Set<String> categoryIds) async {
    state = AsyncData(
      _snapshot(categoryIds: categoryIds, query: state.value?.query ?? ''),
    );
  }

  @override
  Future<void> clearFilters() async {
    state = AsyncData(_snapshot());
  }
}

/// A third penguin the gala's voice memo names, whom the agent suggests.
const _suggestOona = ChangeItem(
  toolName: EventAgentToolNames.suggestPerson,
  args: {
    'personId': 'person-oona-icefin',
    'personName': 'Sergeant Oona Icefin',
    'mention': 'Oona counted the oxygen packs twice',
  },
  humanSummary: 'Add Sergeant Oona Icefin to the event',
);

/// The note the agent wrote of the gala from its voice memos, for the user
/// to add as their own.
ChangeItem _suggestNote() {
  final note = _t(
    'The gala opened on time. Mission Control cleared the ice-pad '
        'trajectory, Oona counted the oxygen packs twice, and the Europa '
        'cargo pods docked just in time for the ceremonial sardines.',
    'Die Gala begann pünktlich. Die Missionskontrolle gab die '
        'Eisplattform-Flugbahn frei, Oona zählte die Sauerstoffpacks zweimal, '
        'und die Europa-Frachtkapseln dockten gerade rechtzeitig für die '
        'Zeremonialsardinen an.',
  );
  return ChangeItem(
    toolName: EventAgentToolNames.suggestNote,
    args: {'text': note},
    humanSummary: 'Add a note: $note',
  );
}

/// Serves the image analyses a capture's photos carry, without a database.
class _FixedImageAnalyses extends LinkedAiResponsesController {
  new(super.entryId, this.responses);

  final List<AiResponseEntry> responses;

  @override
  Future<List<AiResponseEntry>> build() async => responses;
}

AiResponseEntry _imageAnalysis(
  String imageId,
  String oneLiner, {
  String? analysis,
}) {
  final response = TestAiResponseFactory.create(
    id: 'analysis-$imageId',
    response: analysis ?? oneLiner,
    dateFrom: DateTime(2026, 7, 16, 20),
  );
  return response.copyWith(
    data: response.data.copyWith(oneLiner: oneLiner),
  );
}

/// Logical extents the timeline's photo thumbnails take in these captures:
/// the phone row's share of its width, and the cap a desktop row and the
/// analysis sheet reach. A capture asserts its pictures decoded, so a layout
/// change that moves these fails loudly rather than rendering blank.
const List<double> _thumbnailExtents = [
  // A phone row, narrowed by its menu button.
  EventTimelinePhotoThumbnail.minExtent,
  128.8,
  EventTimelinePhotoThumbnail.maxExtent,
];

/// Puts every demo photo in the image cache under the key its timeline
/// thumbnail resolves, since an engine decode never completes under the fake
/// clock a capture runs on.
///
/// The host's `MediaQuery` reports a pixel ratio of 1 while the view renders
/// at [device]'s, so the picture stored under each key is decoded at the
/// device's ratio: the thumbnail lays out the same and stays sharp in the
/// capture.
Future<void> _primeTimelineThumbnails(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Directory documentsDirectory,
  required ManualDemoWorld world,
}) async {
  await tester.runAsync(() async {
    for (final coverImage in world.coverImages) {
      final file = File(
        getFullImagePath(
          coverImage,
          documentsDirectory: documentsDirectory.path,
        ),
      );
      final bytes = await file.readAsBytes();
      for (final extent in _thumbnailExtents) {
        final keyExtent = EventTimelinePhotoThumbnail.decodeExtentFor(
          extent,
          1,
        );
        final pixels = EventTimelinePhotoThumbnail.decodeExtentFor(
          extent,
          device.devicePixelRatio,
        );
        final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
        final codec = await ui.instantiateImageCodecWithSize(
          buffer,
          getTargetSize: (width, height) {
            final scale = math.min(pixels / width, pixels / height);
            return ui.TargetImageSize(
              width: (width * scale).round(),
              height: (height * scale).round(),
            );
          },
        );
        final frame = await codec.getNextFrame();
        final key = await ResizeImage(
          FileImage(file),
          width: keyExtent,
          height: keyExtent,
          policy: ResizeImagePolicy.fit,
        ).obtainKey(ImageConfiguration.empty);
        PaintingBinding.instance.imageCache
          ..evict(key)
          ..putIfAbsent(
            key,
            () => OneFrameImageStreamCompleter(
              SynchronousFuture(ImageInfo(image: frame.image.clone())),
            ),
          );
        frame.image.dispose();
        codec.dispose();
      }
    }
  });
}

Widget _app({
  required Widget home,
  required Brightness brightness,
  required ScreenshotDevice device,
  required List<Override> overrides,
}) {
  return RepaintBoundary(
    key: screenshotBoundaryKey,
    child: ProviderScope(
      overrides: [...companionVoiceOverrides(), ...overrides],
      child: MediaQuery(
        data: MediaQueryData(
          size: device.size,
          disableAnimations: true,
        ),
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
          home: home,
        ),
      ),
    ),
  );
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'events manual screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture manual screenshots.',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);

  late ManualDemoWorld world;
  late MockNavService nav;
  late Directory documentsDirectory;
  late List<CategoryDefinition> categories;
  late List<ResolvedEvent> overviewEvents;
  late JournalEvent detailEvent;
  late List<JournalEntity> detailLinkedEntries;

  setUp(() async {
    world = ManualDemoWorld.penguinLogistics();
    documentsDirectory = await Directory.systemTemp.createTemp(
      'lotti-manual-events-',
    );
    final installedMedia = await installManualDemoMedia(
      world,
      documentsDirectory,
    );
    await transcodeManualDemoMediaToPng(installedMedia);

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

    JournalEvent event({
      required String id,
      required String title,
      required DateTime date,
      required EventStatus status,
      required CategoryDefinition category,
      required String coverArtId,
      required String summary,
      double stars = 0,
      String? languageCode,
    }) => JournalEvent(
      meta: Metadata(
        id: id,
        createdAt: date,
        updatedAt: date,
        dateFrom: date,
        dateTo: date.add(const Duration(hours: 2)),
        categoryId: category.id,
      ),
      data: EventData(
        title: title,
        stars: stars,
        status: status,
        coverArtId: coverArtId,
        languageCode: languageCode,
      ),
      entryText: EntryText(plainText: summary),
    );

    detailEvent = event(
      id: _detailEventId,
      title: _t('Project Waddle launch gala', 'Project-Waddle-Startgala'),
      date: DateTime(2026, 7, 16, 18, 30),
      status: EventStatus.completed,
      category: world.category,
      coverArtId: manualLaunchReviewCoverImageId,
      stars: 5,
      // Set by the agent from the gala's first voice memo.
      languageCode: _t('en', 'de'),
      summary: _t(
        'The habitat passed inspection, all 37 emperor penguins saluted in '
            'roughly the same direction, and the sardine cargo arrived cold.',
        'Das Habitat bestand die Inspektion, alle 37 Kaiserpinguine salutierten '
            'grob in dieselbe Richtung und die Sardinenfracht kam kalt an.',
      ),
    );

    final sardineSummit = event(
      id: 'event-europa-sardine-futures-summit',
      title: _t(
        'Europa sardine futures summit',
        'Europa-Sardinen-Futures-Gipfel',
      ),
      date: DateTime(2026, 8, 3, 14),
      status: EventStatus.planned,
      category: fishDiplomacy,
      coverArtId: manualSardineFuturesCoverImageId,
      summary: _t(
        'Price discovery, cold-chain diplomacy, and formal fish hats.',
        'Preisfindung, Kühlketten-Diplomatie und formelle Fischhüte.',
      ),
    );
    final rollCallGala = event(
      id: 'event-emperor-penguin-roll-call',
      title: _t(
        'Emperor penguin roll-call gala',
        'Kaiserpinguin-Zählappell-Gala',
      ),
      date: DateTime(2026, 7, 12, 17),
      status: EventStatus.completed,
      category: world.category,
      coverArtId: manualRollCallCoverImageId,
      summary: _t(
        'Every penguin was present; two attended twice.',
        'Jeder Pinguin war anwesend; zwei nahmen doppelt teil.',
      ),
      stars: 5,
    );
    final cargoOpening = event(
      id: 'event-europa-cold-chain-opening',
      title: _t(
        'Europa cold-chain grand opening',
        'Eröffnung der Europa-Kühlkette',
      ),
      date: DateTime(2025, 11, 8, 10),
      status: EventStatus.completed,
      category: missionControl,
      coverArtId: manualSardineCargoCoverImageId,
      summary: _t(
        'The ribbon froze before anyone could cut it.',
        'Das Band fror ein, bevor es jemand durchschneiden konnte.',
      ),
      stars: 4,
    );
    final iceGardenOpening = event(
      id: 'event-orbital-ice-garden-opening',
      title: _t(
        'Orbital ice-garden opening',
        'Eröffnung des Orbital-Eisgartens',
      ),
      date: DateTime(2024, 12, 2, 16),
      status: EventStatus.completed,
      category: humanMaintenance,
      coverArtId: manualHeadsetWalkCoverImageId,
      summary: _t(
        'One quiet lap, zero status meetings.',
        'Eine stille Runde, null Statusbesprechungen.',
      ),
      stars: 5,
    );

    FileImage coverProvider(String coverArtId) {
      final image = world.coverImageById(coverArtId);
      return FileImage(
        File(
          getFullImagePath(
            image,
            documentsDirectory: documentsDirectory.path,
          ),
        ),
      );
    }

    ResolvedEvent resolved(
      JournalEvent value,
      CategoryDefinition category,
    ) => ResolvedEvent(
      event: value,
      categoryColor: Color(
        int.parse(category.color!.substring(1), radix: 16) + 0xFF000000,
      ),
      categoryName: category.name,
      coverImage: coverProvider(value.data.coverArtId!),
    );

    overviewEvents = [
      resolved(sardineSummit, fishDiplomacy),
      resolved(detailEvent, world.category),
      resolved(rollCallGala, world.category),
      resolved(cargoOpening, missionControl),
      resolved(iceGardenOpening, humanMaintenance),
    ];

    JournalImage linkedPhoto(
      String imageId,
      DateTime capturedAt,
      String caption,
    ) {
      final source = world.coverImageById(imageId);
      return source.copyWith(
        meta: source.meta.copyWith(
          createdAt: capturedAt,
          updatedAt: capturedAt,
          dateFrom: capturedAt,
          dateTo: capturedAt,
          categoryId: world.category.id,
        ),
        entryText: EntryText(plainText: caption),
      );
    }

    detailLinkedEntries = [
      linkedPhoto(
        manualLaunchReviewCoverImageId,
        DateTime(2026, 7, 16, 18, 35),
        _t(
          'Mission Control declares the ice-pad trajectory officially waddly.',
          'Die Missionskontrolle erklärt die Eisplattform-Flugbahn offiziell '
              'für watschelig.',
        ),
      ),
      JournalEntry(
        meta: Metadata(
          id: 'event-note-pressure-seals',
          createdAt: DateTime(2026, 7, 16, 18, 50),
          updatedAt: DateTime(2026, 7, 16, 18, 50),
          dateFrom: DateTime(2026, 7, 16, 18, 50),
          dateTo: DateTime(2026, 7, 16, 18, 50),
          categoryId: world.category.id,
        ),
        entryText: EntryText(
          plainText: _t(
            'Pressure seals green. Tiny oxygen packs counted twice.',
            'Druckdichtungen grün. Winzige Sauerstoffpakete doppelt gezählt.',
          ),
        ),
      ),
      linkedPhoto(
        manualHabitatCoverImageId,
        DateTime(2026, 7, 16, 19, 5),
        _t(
          'The orbital habitat, five minutes before the ceremonial sardines.',
          'Das Orbital-Habitat, fünf Minuten vor den Zeremonialsardinen.',
        ),
      ),
      linkedPhoto(
        manualSardineCargoCoverImageId,
        DateTime(2026, 7, 16, 19, 20),
        _t(
          'Europa cargo pods arrive at a crisp and diplomatic temperature.',
          'Europa-Frachtkapseln kommen bei knackig-diplomatischer Temperatur an.',
        ),
      ),
      world.fishFeederTask,
      world.sardineCargoTask,
    ];

    nav = MockNavService();
    final projectsTab = MockBeamerDelegate();
    final route = ValueNotifier('/events/$_detailEventId');
    addTearDown(route.dispose);
    when(() => nav.projectsDelegate).thenReturn(projectsTab);
    when(() => nav.isDelegateAllowed(projectsTab)).thenReturn(true);
    when(() => nav.activeRoute).thenReturn(route.value);
    when(() => nav.activeRouteChanges).thenReturn(route);

    final cache = MockEntitiesCacheService();
    when(() => cache.sortedCategories).thenReturn(categories);
    when(() => cache.getCategoryById(any())).thenAnswer((invocation) {
      final id = invocation.positionalArguments.first as String?;
      return categories.where((category) => category.id == id).firstOrNull;
    });

    await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<Directory>(documentsDirectory)
          ..registerSingleton<EditorStateService>(MockEditorStateService())
          ..registerSingleton<EntitiesCacheService>(cache);
      },
    );
  });

  tearDown(() async {
    await tearDownTestGetIt();
    await documentsDirectory.delete(recursive: true);
  });

  List<Override> overviewOverrides() => [
    eventsOverviewControllerProvider.overrideWith(
      () => _ManualEventsOverviewController(overviewEvents),
    ),
  ];

  List<Override> detailOverrides({List<JournalEntity>? linked}) => [
    entryControllerProvider(
      _detailEventId,
    ).overrideWith(() => FakeEntryController(detailEvent)),
    resolvedOutgoingLinkedEntriesProvider(
      _detailEventId,
    ).overrideWithValue(linked ?? detailLinkedEntries),
    // Resolve the event agent synchronously so the hero shows its recap
    // on the first frame.
    eventAgentProvider(_detailEventId).overrideWith(
      (ref) => makeTestIdentity(
        id: _detailAgentId,
        agentId: _detailAgentId,
        kind: 'event_agent',
        displayName: _t('Gala recap', 'Gala-Rückblick'),
      ),
    ),
    // The project the gala was part of, whose page can be reached.
    projectOfEventProvider(
      _detailEventId,
    ).overrideWith((ref) => makeTestProject(title: 'Project Waddle')),
    configFlagProvider(
      enableProjectsFlag,
    ).overrideWith((ref) => Stream.value(true)),
    navServiceProvider.overrideWithValue(nav),
    // Who the gala was with: two of the penguin world's People, so the
    // page shows its People row.
    peopleOnEntryProvider(_detailEventId).overrideWith(
      (ref) => [
        makeTestPerson(
          id: demoUuid('person-pip-frostbeak'),
          title: 'Commander Pip Frostbeak',
          nickname: 'Pip',
        ),
        makeTestPerson(
          id: demoUuid('person-skua-brightwing'),
          title: 'Dr. Skua Brightwing',
          nickname: 'Skua',
        ),
      ],
    ),
    // The agent heard a third penguin named in a voice memo and suggests
    // adding her: one pending row under the recap, to confirm or dismiss.
    eventSuggestionListProvider(_detailEventId).overrideWith((ref) {
      final changeSet = AgentDomainEntity.changeSet(
        id: 'changeset-gala-people',
        agentId: _detailAgentId,
        taskId: _detailEventId,
        threadId: 'thread-gala',
        runKey: 'run-gala',
        status: ChangeSetStatus.pending,
        items: [_suggestOona, _suggestNote()],
        createdAt: DateTime(2026, 7, 16, 21, 40),
        vectorClock: null,
      ) as ChangeSetEntity;
      return UnifiedSuggestionList(
        open: [
          PendingSuggestion(
            changeSet: changeSet,
            itemIndex: 0,
            item: _suggestOona,
            fingerprint: ChangeItem.fingerprint(_suggestOona),
          ),
          PendingSuggestion(
            changeSet: changeSet,
            itemIndex: 1,
            item: _suggestNote(),
            fingerprint: ChangeItem.fingerprint(_suggestNote()),
          ),
        ],
        activity: const [],
      );
    }),
    // The card's freshness strip reads the agent's run state and model: a
    // settled agent on a resolved model, so Update now is live.
    agentIsRunningProvider(
      _detailAgentId,
    ).overrideWith((ref) => Stream.value(false)),
    agentStateProvider(_detailAgentId).overrideWith((ref) => null),
    templateForAgentProvider(_detailAgentId).overrideWith((ref) => null),
    taskAgentResolvedSetupProvider(_detailAgentId).overrideWith(
      (ref) => ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.resolved,
        profile: ResolvedProfile(
          thinkingModelId: 'test-model',
          thinkingProvider: testInferenceProvider(),
          thinkingModel: testAiModel(),
        ),
        source: AgentSetupResolutionSource.baseProfile,
      ),
    ),
    agentReportProvider(_detailAgentId).overrideWith(
      (ref) => makeTestReport(
        agentId: _detailAgentId,
        createdAt: DateTime(2026, 7, 16, 21, 40),
        oneLiner: _recapOneLiner,
        tldr: _t(
          'Mission Control cleared the ice-pad trajectory, the pressure seals '
              'held, and the Europa cargo pods docked in time for the '
              'ceremonial sardines.',
          'Die Missionskontrolle gab die Eisplattform-Flugbahn frei, die '
              'Druckdichtungen hielten, und die Europa-Frachtkapseln dockten '
              'rechtzeitig für die Zeremonialsardinen an.',
        ),
      ),
    ),
    // Two photos carry an image analysis with a one-liner; the third keeps
    // only the user's note, so both caption sources render.
    for (final (imageId, oneLiner, analysis) in [
      (
        manualLaunchReviewCoverImageId,
        _t(
          'Penguins in flight suits beside a glowing launch pad.',
          'Pinguine in Fluganzügen neben einer leuchtenden Startrampe.',
        ),
        _t(
          '## Scene\n'
              'Three emperor penguins in matching flight suits stand on a '
              'frosted launch pad at dusk, the gantry lights glowing blue '
              'behind them.\n\n'
              '## Details\n'
              '- A rocket waits on the pad, its hull dusted with frost.\n'
              '- One penguin holds a clipboard; another salutes.\n'
              '- The ice field beyond is lit by the habitat floodlights.',
          '## Szene\n'
              'Drei Kaiserpinguine in passenden Fluganzügen stehen in der '
              'Dämmerung auf einer bereiften Startrampe, hinter ihnen leuchten '
              'die Lichter des Startturms blau.\n\n'
              '## Details\n'
              '- Eine Rakete wartet auf der Rampe, ihr Rumpf von Reif bedeckt.\n'
              '- Ein Pinguin hält ein Klemmbrett, ein anderer salutiert.\n'
              '- Das Eisfeld dahinter liegt im Flutlicht des Habitats.',
        ),
      ),
      (
        manualSardineCargoCoverImageId,
        _t(
          'Frosted cargo pods stacked in the docking bay.',
          'Bereifte Frachtkapseln, gestapelt in der Andockbucht.',
        ),
        null,
      ),
    ])
      linkedAiResponsesControllerProvider(imageId).overrideWith(
        () => _FixedImageAnalyses(imageId, [
          _imageAnalysis(imageId, oneLiner, analysis: analysis),
        ]),
      ),
    // The page docks the entry action bar, whose mic watches the recorder.
    audioRecorderControllerProvider.overrideWith(
      StubAudioRecorderController.new,
    ),
  ];

  /// The gala's draft, its sentences and the memo two of them rest on.
  final memo = JournalAudio(
    meta: Metadata(
      id: demoUuid('event-gala-memo'),
      createdAt: DateTime(2026, 7, 16, 20, 40),
      updatedAt: DateTime(2026, 7, 16, 20, 40),
      dateFrom: DateTime(2026, 7, 16, 20, 40),
      dateTo: DateTime(2026, 7, 16, 20, 44),
    ),
    data: AudioData(
      dateFrom: DateTime(2026, 7, 16, 20, 40),
      dateTo: DateTime(2026, 7, 16, 20, 44),
      audioFile: 'gala.m4a',
      audioDirectory: '/audio/2026-07-16/',
      duration: const Duration(minutes: 4),
    ),
  );
  final passages = [
    DocumentPassage(
      text: _t(
        'We opened the habitat at half past six, and all 37 emperor penguins '
            'saluted, roughly in the same direction.',
        'Um halb sieben haben wir das Habitat eröffnet, und alle 37 '
            'Kaiserpinguine haben salutiert, grob in dieselbe Richtung.',
      ),
      sourceIds: [_detailEventId, memo.meta.id],
    ),
    DocumentPassage(
      text: _t(
        'Nobody had slept much the night before.',
        'In der Nacht davor hatte niemand viel geschlafen.',
      ),
    ),
    DocumentPassage(
      text: _t(
        'Oona counted the oxygen packs twice, and I counted them again when '
            'she was not looking.',
        'Oona hat die Sauerstoffpacks zweimal gezählt, und ich noch einmal, '
            'als sie nicht hinsah.',
      ),
      sourceIds: [memo.meta.id],
    ),
    DocumentPassage(
      text: _t(
        'Then the cargo pods from Europa docked, the sardines were still '
            'cold, and for a moment it was completely quiet. I want to '
            'remember that.',
        'Dann dockten die Frachtkapseln von Europa an, die Sardinen waren '
            'noch kalt, und einen Moment lang war es ganz still. Das will '
            'ich behalten.',
      ),
      sourceIds: [memo.meta.id, manualSardineCargoCoverImageId],
    ),
  ];
  final draftId = demoUuid('event-gala-report');

  TaskDocumentVersionEntry eventReportText(
    String documentId,
    int number, {
    required TaskDocumentAuthor author,
    List<DocumentPassage> passages = const [],
    String? text,
  }) => TaskDocumentVersionEntry(
    meta: Metadata(
      id: '$documentId-$number',
      createdAt: DateTime(2026, 7, 16, 21, number),
      updatedAt: DateTime(2026, 7, 16, 21, number),
      dateFrom: DateTime(2026, 7, 16, 21, number),
      dateTo: DateTime(2026, 7, 16, 21, number),
    ),
    data: TaskDocumentVersionData(
      documentId: documentId,
      number: number,
      markdown:
          text ??
          '${passages[0].text} ${passages[1].text} ${passages[2].text}\n\n'
              '${passages[3].text}',
      author: author,
      baseVersionId: number == 1 ? null : '$documentId-${number - 1}',
      passages: passages.isEmpty ? null : passages,
      sourceIds: passages.isEmpty
          ? null
          : [_detailEventId, memo.meta.id, manualSardineCargoCoverImageId],
    ),
  );

  TaskDocumentEntry report(
    TaskDocumentVersionEntry current, {
    String? closedWith,
  }) => TaskDocumentEntry(
    meta: Metadata(
      id: current.data.documentId,
      createdAt: DateTime(2026, 7, 16, 21),
      updatedAt: DateTime(2026, 7, 16, 21),
      dateFrom: DateTime(2026, 7, 16, 21),
      dateTo: DateTime(2026, 7, 16, 21),
    ),
    data: TaskDocumentData(
      title: detailEvent.data.title,
      current: current.ref,
      closings: closedWith == null
          ? null
          : [
              TaskDocumentClosing(
                versionId: closedWith,
                title: detailEvent.data.title,
                closedAt: DateTime(2026, 7, 16, 22, 5),
              ),
            ],
    ),
  );

  /// The gala with its report: a draft, with [closed] one that was closed, or with
  /// [changed] one that had a word changed since.
  List<Override> eventReportOverrides({
    bool closed = false,
    bool changed = false,
    bool none = false,
  }) {
    final draft = eventReportText(
      draftId,
      1,
      author: TaskDocumentAuthor.agent,
      passages: passages,
    );
    final edited = eventReportText(
      draftId,
      2,
      author: TaskDocumentAuthor.user,
      passages: [
        passages[0],
        passages[1].copyWith(confirmed: true),
        passages[2],
        passages[3],
      ],
      text: draft.data.markdown.replaceFirst('37', '36'),
    );
    final versions = changed ? [edited, draft] : [draft];
    final documents = [
      if (!none)
        report(
          versions.first,
          closedWith: closed || changed ? draft.id : null,
        ),
    ];
    return [
      ...detailOverrides(linked: [...detailLinkedEntries, memo]),
      entryControllerProvider(memo.meta.id).overrideWith(
        () => FakeEntryController(memo),
      ),
      taskDocumentRepositoryProvider.overrideWithValue(
        MockTaskDocumentRepository(),
      ),
      taskDocumentsProvider(_detailEventId).overrideWith((ref) => documents),
      for (final document in documents) ...[
        taskDocumentGoneProvider((
          taskId: _detailEventId,
          documentId: document.id,
        )).overrideWith((ref) => false),
        taskDocumentCurrentVersionProvider((
          taskId: _detailEventId,
          documentId: document.id,
        )).overrideWith(
          (ref) async => versions.first,
        ),
        taskDocumentVersionsProvider((
          taskId: _detailEventId,
          documentId: document.id,
        )).overrideWith((ref) async => versions),
      ],
      eventMaterialProvider(_detailEventId).overrideWith(
        (ref) async => (
          entries: [
            for (final id in [memo.meta.id, manualSardineCargoCoverImageId])
              (id: id, at: DateTime(2026, 7, 16, 20), text: 'said'),
          ],
          withheld: 0,
          hasReport: !none,
        ),
      ),
    ];
  }

  Future<void> pumpSurface(
    WidgetTester tester, {
    required ScreenshotDevice device,
    required Brightness brightness,
    required Widget home,
    required List<Override> overrides,
  }) async {
    applyScreenshotDevice(tester, device);
    await primeManualDemoCoverArt(
      tester,
      documentsDirectory: documentsDirectory,
      world: world,
      extents: const [360],
      includeRawFileImage: true,
    );
    await _primeTimelineThumbnails(
      tester,
      device: device,
      documentsDirectory: documentsDirectory,
      world: world,
    );
    final platform = device.isPhone
        ? TargetPlatform.android
        : TargetPlatform.linux;
    await withTargetPlatform(platform, () async {
      await withClock(Clock.fixed(manualDemoNow), () async {
        await tester.pumpWidget(
          _app(
            home: const SizedBox(key: _precacheKey),
            brightness: brightness,
            device: device,
            overrides: overrides,
          ),
        );
        final context = tester.element(find.byKey(_precacheKey));
        final decodeWidth = device.size.width.round();
        await tester.runAsync(() async {
          for (final coverImage in world.coverImages) {
            final file = File(
              getFullImagePath(
                coverImage,
                documentsDirectory: documentsDirectory.path,
              ),
            );
            await precacheImage(
              ResizeImage(
                FileImage(file),
                width: decodeWidth,
                policy: ResizeImagePolicy.fit,
              ),
              context,
            );
          }
        });
        await tester.pumpWidget(
          _app(
            home: home,
            brightness: brightness,
            device: device,
            overrides: overrides,
          ),
        );
        await settleFrames(tester, 12);
      });
    });
  }

  // Every scenario runs under the demo clock, not only its first pump: the
  // overview splits Upcoming from past on each build, and a search or filter
  // rebuild outside the zone would fall back to the capture day.
  void pinnedTestWidgets(String description, WidgetTesterCallback callback) =>
      testWidgets(
        description,
        (tester) =>
            withClock(Clock.fixed(manualDemoNow), () => callback(tester)),
      );

  for (final device in [proDevice, desktopDevice]) {
    final viewport = device.isPhone ? 'mobile' : 'desktop';
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final theme = brightness.name;

      pinnedTestWidgets('$viewport events overview — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          home: const EventsOverviewPage(),
          overrides: overviewOverrides(),
        );
        expect(find.byType(EventsOverviewView), findsOneWidget);
        expect(
          find.text(
            _t(
              'Europa sardine futures summit',
              'Europa-Sardinen-Futures-Gipfel',
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            _t('Project Waddle launch gala', 'Project-Waddle-Startgala'),
          ),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'events_overview_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      pinnedTestWidgets('$viewport events search — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          home: const EventsOverviewPage(),
          overrides: overviewOverrides(),
        );
        // A substring of the gala's own localized title: Czech and Danish
        // titles contain no "gala", and a lone "Slavnostní" also matches the
        // summit's description.
        await tester.enterText(
          find.byType(TextField),
          manualScreenshotText(
            en: 'gala',
            de: 'gala',
            fr: 'Gala',
            it: 'gala',
            es: 'Gala',
            cs: 'Slavnostní spuštění',
            nl: 'gala',
            ro: 'Gala',
            pt: 'Gala',
            da: 'galla',
            sv: 'gala',
          ),
        );
        await settleFrames(tester, 6);
        expect(
          find.text(
            _t('Project Waddle launch gala', 'Project-Waddle-Startgala'),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            _t(
              'Europa sardine futures summit',
              'Europa-Sardinen-Futures-Gipfel',
            ),
          ),
          findsNothing,
        );
        await captureScreenshot(
          tester,
          'events_search_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      pinnedTestWidgets('$viewport events filtered — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          home: const EventsOverviewPage(),
          overrides: overviewOverrides(),
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byType(EventsOverviewView)),
        );
        await container
            .read(eventsOverviewControllerProvider.notifier)
            .setCategoryIds({categories[0].id, categories[1].id});
        await settleFrames(tester, 6);
        expect(find.byType(ActiveFilterChip), findsNWidgets(2));
        await captureScreenshot(
          tester,
          'events_filtered_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      pinnedTestWidgets('$viewport events filter modal — $theme', (
        tester,
      ) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          home: const EventsOverviewPage(),
          overrides: overviewOverrides(),
        );
        await tester.tap(find.byIcon(LottiIcons.filter));
        await settleFrames(tester, 12);
        expect(find.byType(DesignSystemFilterSelectionPage), findsOneWidget);
        await captureScreenshot(
          tester,
          'events_filter_modal_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      pinnedTestWidgets('$viewport event detail — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          home: EventDetailPage(eventId: _detailEventId),
          overrides: detailOverrides(),
        );
        expect(find.byType(EventDetailView), findsOneWidget);
        expect(
          find.text(
            _t('Project Waddle launch gala', 'Project-Waddle-Startgala'),
          ),
          findsOneWidget,
        );
        expect(
          find.text(_t('Penguin Operations', 'Pinguinbetrieb')),
          findsOneWidget,
        );
        // Capture the event page with its recap, without opening a sheet.
        expect(find.text(_recapOneLiner), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EventAiSummaryCard),
            matching: find.bySemanticsLabel(
              _messages(tester).aiCardTitle,
            ),
          ),
          findsOneWidget,
        );
        final galleryImages = find.descendant(
          of: find.byType(EventPhotoGrid),
          matching: find.byType(RawImage),
        );
        expect(galleryImages, findsNWidgets(3));
        for (var index = 0; index < 3; index++) {
          expect(
            tester.renderObject<RenderImage>(galleryImages.at(index)).image,
            isNotNull,
          );
        }
        await captureScreenshot(
          tester,
          'events_detail_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      pinnedTestWidgets('$viewport event timeline — $theme', (tester) async {
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          home: EventDetailPage(eventId: _detailEventId),
          overrides: detailOverrides(),
        );
        final detail = find.byType(EventDetailView);
        final scrollable = find.descendant(
          of: detail,
          matching: find.byType(Scrollable),
        );
        // On a phone the linked tasks follow the timeline, so scrolling to a
        // task title lands on the timeline rows. On desktop the tasks sit in
        // the right rail and are already on screen; scroll the main column to
        // the last timeline row's caption instead so the rows are in view.
        await tester.scrollUntilVisible(
          device.isPhone
              ? find.text(
                  _t(
                    'Recalibrate the zero-gravity fish feeder',
                    'Schwerelosen Fischfütterer neu kalibrieren',
                  ),
                )
              : find.text(
                  _t(
                    'Frosted cargo pods stacked in the docking bay.',
                    'Bereifte Frachtkapseln, gestapelt in der Andockbucht.',
                  ),
                ),
          360,
          scrollable: scrollable.first,
        );
        await settleFrames(tester, 4);
        expect(
          find.text(_messages(tester).eventsPhotosSection),
          findsOneWidget,
        );
        expect(
          find.text(_messages(tester).eventsTimelineSection),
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
        final timelineImages = find.descendant(
          of: find.byType(EventTimelinePhotoThumbnail),
          matching: find.byType(Image),
        );
        expect(timelineImages, findsNWidgets(3));
        for (var index = 0; index < 3; index++) {
          final rawImage = find.descendant(
            of: timelineImages.at(index),
            matching: find.byType(RawImage),
          );
          expect(rawImage, findsOneWidget);
          expect(
            tester.renderObject<RenderImage>(rawImage).image,
            isNotNull,
          );
        }
        await captureScreenshot(
          tester,
          'events_timeline_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      for (final (name, overrides) in [
        ('offer', () => eventReportOverrides(none: true)),
        ('report', () => eventReportOverrides(closed: true)),
      ]) {
        pinnedTestWidgets('$viewport event $name — $theme', (tester) async {
          // Over, and still as it was planned: its report completes it.
          if (name == 'offer') {
            detailEvent = detailEvent.copyWith(
              data: detailEvent.data.copyWith(
                status: EventStatus.planned,
                stars: 0,
              ),
            );
          }
          await pumpSurface(
            tester,
            device: device,
            brightness: brightness,
            home: EventDetailPage(eventId: _detailEventId),
            overrides: overrides(),
          );
          final messages = _messages(tester);
          expect(
            find.text(
              name == 'offer'
                  ? messages.eventReportWrite
                  : messages.eventReportTitle,
            ),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'events_${name}_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      }

      pinnedTestWidgets('$viewport event status — $theme', (tester) async {
        detailEvent = detailEvent.copyWith(
          data: detailEvent.data.copyWith(
            status: EventStatus.planned,
            stars: 0,
          ),
        );
        await pumpSurface(
          tester,
          device: device,
          brightness: brightness,
          home: EventDetailPage(eventId: _detailEventId),
          overrides: eventReportOverrides(none: true),
        );
        await tester.tap(find.text(_messages(tester).eventsStatusPlanned));
        await settleFrames(tester, 12);
        expect(find.byType(EventStatusModalContent), findsOneWidget);
        await captureScreenshot(
          tester,
          'events_status_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      Future<void> openReport(
        WidgetTester tester, {
        bool closed = false,
        bool changed = false,
      }) => pumpSurface(
        tester,
        device: device,
        brightness: brightness,
        home: EventReportPage(eventId: _detailEventId, documentId: draftId),
        overrides: eventReportOverrides(closed: closed, changed: changed),
      );

      for (final (name, open) in <(String, Finder?)>[
        ('draft', null),
        ('closing', find.byKey(EventReportPage.closeKey)),
        ('closed', null),
        ('changed', null),
        ('history', find.byKey(TaskDocumentPageKeys.history)),
      ]) {
        pinnedTestWidgets('$viewport report $name — $theme', (tester) async {
          await openReport(
            tester,
            closed: name == 'closed',
            changed: name == 'changed' || name == 'history',
          );
          if (open != null) {
            await tester.tap(open);
            await settleFrames(tester, 12);
          }
          final messages = tester
              .element(find.byType(EventReportPage))
              .messages;
          expect(
            switch (name) {
              'closing' => find.byType(EventReportClosing),
              'history' => find.byType(TaskDocumentHistory),
              'draft' => find.textContaining(messages.eventReportDraft),
              _ => find.textContaining(messages.eventReportTitle),
            },
            findsWidgets,
          );
          expect(find.byKey(EventReportPage.closeKey), switch (name) {
            'closed' => findsNothing,
            _ => findsOneWidget,
          });
          await captureScreenshot(
            tester,
            'events_report_${name}_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      }

      pinnedTestWidgets('$viewport report sentence — $theme', (tester) async {
        await openReport(tester);
        await tester.tapOnText(
          find.textRange.ofSubstring(passages[2].text.substring(0, 20)),
        );
        await settleFrames(tester, 12);
        expect(
          find.descendant(
            of: find.byType(EventReportSentence),
            matching: find.text(
              tester
                  .element(find.byType(EventReportSentence))
                  .messages
                  .eventsVoiceNote,
            ),
          ),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'events_report_sentence_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      if (brightness == Brightness.light) {
        pinnedTestWidgets('$viewport event photo analysis — light', (
          tester,
        ) async {
          await pumpSurface(
            tester,
            device: device,
            brightness: brightness,
            home: EventDetailPage(eventId: _detailEventId),
            overrides: detailOverrides(),
          );
          final thumbnail = find.byType(EventTimelinePhotoThumbnail).first;
          await tester.scrollUntilVisible(
            thumbnail,
            320,
            scrollable: find
                .descendant(
                  of: find.byType(EventDetailView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await settleFrames(tester, 4);
          await tester.tap(thumbnail);
          await settleFrames(tester, 12);
          expect(find.byType(EventPhotoAnalysisView), findsOneWidget);
          expect(
            find.text(_messages(tester).eventsPhotoAnalysisTitle),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'events_photo_analysis_${viewport}_light',
            subdir: _subdir,
          );
        });
      }

      if (device.isPhone && brightness == Brightness.light) {
        pinnedTestWidgets('mobile event photo viewer — light', (tester) async {
          await pumpSurface(
            tester,
            device: device,
            brightness: brightness,
            home: EventDetailPage(eventId: _detailEventId),
            overrides: detailOverrides(),
          );
          final grid = find.byType(EventPhotoGrid);
          await tester.scrollUntilVisible(
            grid,
            320,
            scrollable: find
                .descendant(
                  of: find.byType(EventDetailView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          // The grid's first tile, scrolled clear of the docked action bar
          // the taller recap card (two proposals) would otherwise leave it
          // under.
          final tile = find
              .descendant(of: grid, matching: find.byType(InkWell))
              .first;
          await tester.ensureVisible(tile);
          await settleFrames(tester, 4);
          await tester.tap(tile);
          await settleFrames(tester, 8);
          expect(find.byType(EventPhotoGalleryViewer), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          final viewerImages = find.byWidgetPredicate(
            (widget) => widget is Image && widget.image is FileImage,
          );
          expect(viewerImages, findsWidgets);
          final rawViewerImage = find.descendant(
            of: viewerImages.first,
            matching: find.byType(RawImage),
          );
          expect(rawViewerImage, findsOneWidget);
          expect(
            tester.renderObject<RenderImage>(rawViewerImage).image,
            isNotNull,
          );
          await captureScreenshot(
            tester,
            'events_photo_viewer_mobile_light',
            subdir: _subdir,
          );
        });
      }
    }
  }
}
