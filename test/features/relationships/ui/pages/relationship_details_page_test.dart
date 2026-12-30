import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/ai/services/transcript_correction_service.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/captions/ds_tiered_text.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/layout/detail_split_view.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_row.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/relationships/model/relationship_health_metrics.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/service/contact_launcher.dart';
import 'package:lotti/features/relationships/service/pending_interaction_store.dart';
import 'package:lotti/features/relationships/service/person_capture_sorter.dart';
import 'package:lotti/features/relationships/service/person_photo_timeline_trigger.dart';
import 'package:lotti/features/relationships/state/person_capture_providers.dart';
import 'package:lotti/features/relationships/state/relationship_agent_providers.dart';
import 'package:lotti/features/relationships/ui/pages/relationship_details_page.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/features/relationships/ui/widgets/check_in_capture_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/person_capture_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/person_timeline_view.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_action_bar.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_briefing_card.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_chat_pane.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/picker/entity_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/fts5_stubs.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/transcript_corrections.dart';
import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../helpers/check_in_speech_fakes.dart';
import '../../helpers/fake_contact_launcher.dart';
import '../../helpers/fake_pending_interaction_store.dart';
import '../../helpers/person_timeline_fakes.dart';

void main() {
  final testDate = DateTime(2026, 8, 13, 10, 30);
  // The morning after the fixture's date: the cadence pills are computed
  // against the clock, so every header assertion pumps under this one.
  final now = DateTime(2026, 8, 14, 10, 30);

  // The briefing card's attribution row is laid out against real glyph
  // widths: under the test font's square glyphs "This report · " alone is
  // wider than the card leaves it. Without this the file passed only when an
  // earlier test in the same CI shard had loaded the fonts.
  setUpAll(loadAppFonts);

  late MockRelationshipRepository mockRepository;
  late MockRelationshipAgentService mockAgentService;
  late MockRelationshipReminderService mockReminders;
  late MockUpdateNotifications mockNotifications;
  late MockEntitiesCacheService mockCache;
  late TestGetItMocks testServices;

  Metadata meta(String id, {String? categoryId, bool? private}) => Metadata(
    id: id,
    createdAt: testDate,
    updatedAt: testDate,
    dateFrom: testDate,
    dateTo: testDate,
    categoryId: categoryId,
    private: private,
  );

  RelationshipEntry relationship({
    bool important = false,
    int? cadenceDays,
    RelationshipStatus? status,
    List<ContactChannel> contactChannels = const [],
    String? categoryId,
    bool? private,
  }) => RelationshipEntry(
    meta: meta('rel-1', categoryId: categoryId, private: private),
    data: RelationshipData(
      title: 'Anna',
      nickname: 'Sis',
      important: important,
      checkInCadenceDays: cadenceDays,
      contactChannels: contactChannels,
      status:
          status ??
          RelationshipStatus.active(
            id: 'status-1',
            createdAt: testDate,
            utcOffset: 0,
          ),
    ),
  );

  Task task(
    String id, {
    String title = 'Prepare the call',
    String? categoryId,
  }) => JournalEntity.task(
    meta: meta(id, categoryId: categoryId),
    data: TaskData(
      status: TaskStatus.open(
        id: 'ts-$id',
        createdAt: testDate,
        utcOffset: 0,
      ),
      dateFrom: testDate,
      dateTo: testDate,
      statusHistory: const [],
      title: title,
    ),
  ) as Task;

  CheckInEntry checkIn(
    String id, {
    CheckInSentiment? sentiment,
    List<String> topics = const [],
    String? narrative,
    String? attention,
    Duration length = Duration.zero,
  }) => CheckInEntry(
    meta: meta(id).copyWith(dateTo: testDate.add(length)),
    data: CheckInData(
      relationshipId: 'rel-1',
      interactionType: CheckInInteractionType.call,
      sentiment: sentiment,
      topics: topics,
      payAttentionTo: attention,
    ),
    entryText: narrative == null ? null : EntryText(plainText: narrative),
  );

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    testServices = await setUpTestGetIt();
    // The page is a full scroll — hero, header, cards, then the log — and
    // the default 800x600 surface leaves the Tasks card and most check-in
    // rows unbuilt, where a tap lands on nothing. Tall enough for every
    // section to be on screen at once; desktop tests set their own size.
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.single
      ..physicalSize = const Size(1000, 2400)
      ..devicePixelRatio = 1;
    mockRepository = MockRelationshipRepository();
    mockNotifications = testServices.updateNotifications;
    // The header's eyebrow and the form's CategoryField resolve the category
    // name through the cache; the picker reads its sorted categories.
    mockCache = MockEntitiesCacheService();
    when(() => mockCache.getCategoryById(any())).thenReturn(null);
    when(() => mockCache.sortedCategories).thenReturn([]);
    getIt.registerSingleton<EntitiesCacheService>(mockCache);
    // Most tests exercise other sections; linked tasks default to empty.
    when(
      () => mockRepository.getLinkedTasks('rel-1'),
    ).thenAnswer((_) async => []);
    when(
      () => mockRepository.getEntriesForCheckIns(any()),
    ).thenAnswer((_) async => const {});
    mockAgentService = MockRelationshipAgentService();
    when(
      () => mockAgentService.handleRelationshipDeleted(any()),
    ).thenAnswer((_) async => true);
    mockReminders = MockRelationshipReminderService();
    when(() => mockReminders.clearFor(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.single.reset();
    await tearDownTestGetIt();
  });

  Widget buildPage({
    List<Override> overrides = const [],
    MediaQueryData? mediaQueryData,
    List<JournalEntity> timelineEntries = const [],
    String relationshipId = 'rel-1',
    VoidCallback? onBack,
  }) => makeTestableWidgetNoScroll(
    RelationshipDetailsPage(relationshipId: relationshipId, onBack: onBack),
    mediaQueryData: mediaQueryData,
    overrides: [
      // The app bootstrap's override: the header's category selector names
      // the category through it.
      entitiesCacheServiceProvider.overrideWithValue(mockCache),
      relationshipRepositoryProvider.overrideWithValue(mockRepository),
      personTimelineOverride(entries: timelineEntries),
      // The action bar's record button watches the app-wide recorder.
      audioRecorderControllerProvider.overrideWith(
        FakeAudioRecorderController.new,
      ),
      relationshipAgentServiceProvider.overrideWithValue(mockAgentService),
      relationshipReminderServiceProvider.overrideWithValue(mockReminders),
      ...overrides,
    ],
  );

  /// Pumps the page under the fixed clock the header pills are read against.
  Future<void> pumpPage(
    WidgetTester tester, {
    List<Override> overrides = const [],
    MediaQueryData? mediaQueryData,
    List<JournalEntity> timelineEntries = const [],
  }) => withClock(Clock.fixed(now), () async {
    await tester.pumpWidget(
      buildPage(
        overrides: withServiceOverrides(overrides),
        mediaQueryData: mediaQueryData,
        timelineEntries: timelineEntries,
      ),
    );
    await tester.pumpAndSettle();
  });

  /// Delete lives in the hero's overflow menu.
  Future<void> openDelete(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('person-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LottiIcons.delete));
    await tester.pumpAndSettle();
  }

  DsPill pill(WidgetTester tester, String key) =>
      tester.widget<DsPill>(find.byKey(ValueKey(key)));

  /// The header's reminders control: a button naming the rhythm.
  String reminders(WidgetTester tester) => tester
      .widget<DesignSystemButton>(
        find.byKey(const ValueKey('person-pill-reminders')),
      )
      .label;

  /// The bar's **+ Add**, then one of its menu's rows.
  Future<void> addFromMenu(WidgetTester tester, String choice) async {
    await tester.tap(find.byKey(const ValueKey('person-action-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('person-create-$choice')));
    await tester.pumpAndSettle();
  }

  /// A check-in's caption line on its timeline row: the feeling, then the
  /// topics.
  String checkInFooter(WidgetTester tester) => tester
      .widget<Text>(
        find.byKey(const ValueKey('person-timeline-check-in-footer')),
      )
      .data!;

  testWidgets('a row a screen and more behind the reader stays built, so the '
      'way back up meets the same row', (tester) async {
    // Sixty check-ins on a phone: far more history than the screen holds.
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    when(
      () => mockRepository.getRelationshipById('rel-1'),
    ).thenAnswer((_) async => relationship());
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer(
      (_) async => [for (var i = 0; i < 60; i++) checkIn('check-in-$i')],
    );
    await pumpPage(tester);

    const firstRow = ValueKey('person-timeline-row-check-in-0');
    final built = tester.element(
      find.byKey(firstRow, skipOffstage: false),
    );
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    final rowTop = tester
        .getTopLeft(find.byKey(firstRow, skipOffstage: false))
        .dy;

    // The row ends up 1,200 px above the top of the screen: well past the
    // 250 a list keeps by default, inside the two screens this page keeps.
    position.jumpTo(position.pixels + rowTop + 1200);
    await tester.pump();
    expect(
      tester.getBottomLeft(find.byKey(firstRow, skipOffstage: false)).dy,
      lessThan(-1000),
      reason: 'the row is far behind the reader',
    );
    position.jumpTo(0);
    await tester.pump();

    expect(built.mounted, isTrue, reason: 'never dropped');
    expect(
      identical(
        tester.element(find.byKey(firstRow, skipOffstage: false)),
        built,
      ),
      isTrue,
    );
  });

  testWidgets('a slow drag back up from deep in the history moves it with '
      'the finger all the way to the top: the blocks above it were never '
      'dropped, so none comes back at another height', (tester) async {
    // Sixty check-ins on a phone, and a call just placed: the offer under the
    // name reads its marker when it is built, so a rebuilt one is nothing
    // for a moment and then a card. In a lazy list the blocks above the
    // history were dropped a cache extent behind the reader and built again
    // on the way back; the list corrected the scroll offset for the height
    // that changed, which dropped them again — the history snapped back to
    // one place for as long as the drag stayed slow.
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    when(
      () => mockRepository.getRelationshipById('rel-1'),
    ).thenAnswer((_) async => relationship());
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer(
      (_) async => [
        for (var i = 0; i < 60; i++)
          checkIn('check-in-$i', narrative: 'What Pip said, part $i.'),
      ],
    );
    await pumpPage(
      tester,
      overrides: [
        pendingInteractionStoreProvider.overrideWithValue(
          FakePendingInteractionStore((
            relationshipId: 'rel-1',
            interactionType: CheckInInteractionType.call,
            startedAt: DateTime(2026, 8, 14, 10, 19),
          )),
        ),
      ],
    );
    final offer = find.byKey(
      const ValueKey('person-post-call-offer'),
      skipOffstage: false,
    );
    expect(offer, findsOneWidget);
    final built = tester.element(offer);
    final scrollable = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;

    // Far enough that every block above the history is past the two screens
    // the page keeps built.
    tester.state<ScrollableState>(scrollable).position.jumpTo(3600);
    await tester.pump();
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(
      tester.getBottomLeft(offer).dy,
      lessThan(-2500),
      reason: 'the offer is far behind the reader',
    );
    expect(built.mounted, isTrue, reason: 'never dropped');

    const step = 8.0;
    final gesture = await tester.startGesture(const Offset(195, 400));
    // Past the touch slop, so every move after it is the scroll's.
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 16));
    final strays = <String>[];
    while (position.pixels > step) {
      final pixels = position.pixels;
      // The offer while the history is still below the screen's top edge.
      final onStage = find.byType(PersonTimelineRow).evaluate();
      final tracked = onStage.isEmpty ? built : onStage.first;
      double top() =>
          (tracked.renderObject! as RenderBox).localToGlobal(Offset.zero).dy;
      final before = top();
      await gesture.moveBy(const Offset(0, step));
      await tester.pump(const Duration(milliseconds: 16));
      final scrolled = position.pixels - pixels;
      final moved = top() - before;
      if ((scrolled + step).abs() > 0.01 || (moved - step).abs() > 0.01) {
        strays.add('at $pixels: offset $scrolled, row $moved');
      }
    }
    await gesture.up();
    await tester.pump();

    expect(strays, isEmpty, reason: 'each frame is the finger, $step px');
    expect(identical(tester.element(offer), built), isTrue);
  });

  testWidgets('tapping the hero avatar opens the photo sheet', (tester) async {
    when(
      () => mockRepository.getRelationshipById('rel-1'),
    ).thenAnswer((_) async => relationship());
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    await pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('person-hero-avatar-tap')));
    await tester.pumpAndSettle();

    expect(find.text('Photo of Anna'), findsOneWidget);
    expect(find.byKey(const ValueKey('person-photo-privacy')), findsOneWidget);
    expect(find.byKey(const ValueKey('person-photo-choose')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('person-photo-remove')),
      findsNothing,
      reason: 'a person without a photo has nothing to remove',
    );
  });

  // ADR 0200: an event with the person that took place is contact, so the
  // header dates the last contact and the next due day from it.
  testWidgets('an event on the timeline after the last check-in is the last '
      'contact the header names and counts the cadence from', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(important: true, cadenceDays: 14),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => [checkIn('check-1')]);
    final breakfast = DateTime(2026, 8, 14, 8);

    await pumpPage(
      tester,
      timelineEntries: [
        JournalEntity.event(
          meta: Metadata(
            id: 'breakfast',
            createdAt: breakfast,
            updatedAt: breakfast,
            dateFrom: breakfast,
            dateTo: breakfast,
          ),
          data: const EventData(
            title: 'Breakfast',
            stars: 0,
            status: EventStatus.completed,
          ),
        ),
      ],
    );

    expect(
      tester
          .widget<RelationshipLineWithDate>(
            find.byKey(const ValueKey('person-one-liner')),
          )
          .text,
      'Sis · last spoke Today 08:00',
    );
    expect(pill(tester, 'person-pill-next-due').label, 'Next due Fri 28 Aug');
  });

  testWidgets(
    'renders the header block (eyebrow, name, one-liner, pills) and the '
    'check-in rows',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(important: true, cadenceDays: 14),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer(
        (_) async => [
          checkIn(
            'check-1',
            sentiment: CheckInSentiment.good,
            topics: ['travel'],
            narrative: 'Planned the summer trip.',
            length: const Duration(minutes: 11),
          ),
        ],
      );

      await pumpPage(tester);

      expect(find.text('Anna'), findsOneWidget);
      // No category: the slot offers one. Reminders are the pill's to say.
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('category-crumb-label')))
            .data,
        'Set category',
      );
      expect(
        tester
            .widget<RelationshipLineWithDate>(
              find.byKey(const ValueKey('person-one-liner')),
            )
            .text,
        'Sis · last spoke Yesterday 10:30',
      );
      expect(pill(tester, 'person-pill-cadence').label, 'On track');
      expect(reminders(tester), 'Every two weeks');
      expect(pill(tester, 'person-pill-next-due').label, 'Next due Thu 27 Aug');
      // The star is gone: reminders live in the reminders control.
      expect(find.byIcon(LottiIcons.star), findsNothing);

      // The check-in is a row on the person's timeline: when, how and how
      // long on the meta line, the words, then how it felt and what about.
      final row = find.byKey(const ValueKey('person-timeline-row-check-1'));
      expect(
        tester
            .widget<DsTieredText>(
              find.descendant(of: row, matching: find.byType(DsTieredText)),
            )
            .tiers
            .first,
        'Yesterday 10:30 · Call · 11 min',
      );
      expect(checkInFooter(tester), 'Good · travel');
      expect(
        find.descendant(
          of: row,
          matching: find.text('Planned the summer trip.'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('the eyebrow names the category the person is filed under', (
    tester,
  ) async {
    when(() => mockCache.getCategoryById('cat-1')).thenReturn(
      CategoryTestUtils.createTestCategory(
        id: 'cat-1',
        name: 'Penguin Operations',
      ),
    );
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(important: true, categoryId: 'cat-1'),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    await pumpPage(tester);

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('category-crumb-label')))
          .data,
      'Penguin Operations',
    );
  });

  testWidgets('a standing briefing names the band in its opened reading, and '
      'nowhere else', (tester) async {
    final agentId = relationshipAgentIdFor('rel-1');
    final report = AgentDomainEntity.agentReport(
      id: 'report-1',
      agentId: agentId,
      scope: AgentReportScopes.current,
      createdAt: testDate,
      vectorClock: null,
      content: 'Anna is in good spirits.',
      provenance: {
        RelationshipReportProvenanceKeys.healthBand: 'thriving',
        RelationshipReportProvenanceKeys.healthRationale: 'Two calls.',
      },
    ) as AgentReportEntity;
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(important: true),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    await pumpPage(
      tester,
      overrides: [
        agentReportProvider(agentId).overrideWith((ref) async => report),
        agentIdentityProvider(agentId).overrideWith((ref) async => null),
      ],
    );

    // A band keeps reading as current long after the briefing it came from
    // stopped being so, so the header carries no undated copy of it and the
    // card names it only beside the check-ins it was read from.
    expect(find.byKey(const ValueKey('person-pill-health')), findsNothing);
    expect(find.byType(RelationshipBriefingCard), findsOneWidget);
    expect(find.textContaining('Anna is in good spirits.'), findsOneWidget);
    expect(find.textContaining('Thriving'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('relationship-briefing-expand')),
    );
    await tester.pump();
    expect(find.textContaining('Thriving'), findsOneWidget);
  });

  testWidgets('opens in one step once the briefing is read, and a briefing '
      'written again out of sight leaves the history where it is', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    final agentId = relationshipAgentIdFor('rel-1');
    AgentReportEntity briefing(String words) => AgentDomainEntity.agentReport(
      id: 'report-1',
      agentId: agentId,
      scope: AgentReportScopes.current,
      createdAt: testDate,
      vectorClock: null,
      tldr: words,
      content: words,
    ) as AgentReportEntity;
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(important: true),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer(
      (_) async => [for (var i = 0; i < 30; i++) checkIn('check-in-$i')],
    );
    final first = Completer<AgentDomainEntity?>();
    FutureOr<AgentDomainEntity?> report = first.future;

    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        buildPage(
          overrides: withServiceOverrides([
            agentReportProvider(agentId).overrideWith((ref) => report),
            agentIdentityProvider(agentId).overrideWith((ref) async => null),
          ]),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(DesignSystemSpinner), findsOneWidget);
      expect(find.byType(CustomScrollView), findsNothing);
      // Back works while it loads.
      expect(
        find.byKey(const ValueKey('person-page-state-back')),
        findsOneWidget,
      );

      first.complete(briefing('Short.'));
      await tester.pumpAndSettle();
      final card = find.byType(RelationshipBriefingCard, skipOffstage: false);
      expect(card, findsOneWidget);

      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      position.jumpTo(position.pixels + tester.getRect(card).bottom + 200);
      await tester.pump();
      const readKey = ValueKey('person-timeline-row-check-in-4');
      final before = (
        row: tester.getTopLeft(find.byKey(readKey)).dy,
        offset: position.pixels,
        card: tester.getSize(card).height,
      );

      report = briefing(List.filled(20, 'Much more to say.').join(' '));
      ProviderScope.containerOf(
        tester.element(find.byType(RelationshipDetailsPage)),
      ).invalidate(agentReportProvider(agentId));
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          tester.getTopLeft(find.byKey(readKey)).dy,
          closeTo(before.row, .1),
          reason: 'frame $frame',
        );
      }
      final growth = tester.getSize(card).height - before.card;
      expect(growth, greaterThan(20));
      expect(position.pixels, closeTo(before.offset + growth, .1));
    });
  });

  testWidgets('the Next time card appears only when the latest check-in '
      'carries guidance', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer(
      (_) async => [
        checkIn('check-2', attention: 'Ask how the move went.'),
        checkIn('check-1', attention: 'Older guidance.'),
      ],
    );

    await pumpPage(tester);

    expect(find.byKey(const ValueKey('person-brief')), findsOne);
    expect(find.text('Ask how the move went.'), findsOneWidget);
    expect(find.text('Older guidance.'), findsNothing);
    // The user's own notes lead the page: under the briefing they sat below
    // a phone's first screen, in the minute before a call.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('person-brief'))).dy,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(const ValueKey('relationship-briefing-card')),
            )
            .dy,
      ),
    );
  });

  testWidgets('a quick check-in without notes does not erase Next time: the '
      'card keeps the newest notes there are, and says where they are from', (
    tester,
  ) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer(
      (_) async => [
        checkIn('check-2', narrative: 'Quick hello.'),
        checkIn('check-1', attention: 'Ask how the move went.'),
      ],
    );
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);

    await pumpPage(tester);

    expect(find.text('Ask how the move went.'), findsOneWidget);
    // Where they are from is a way into that check-in — the older one that
    // holds them, not the newest.
    await tester.tap(find.byKey(const ValueKey('person-next-time-open')));
    await tester.pumpAndSettle();
    expect(navigated, ['/people/rel-1/check-ins/check-1']);
  });

  testWidgets(
    'a synced cadence outside the presets reads as "every N days" rather '
    'than being rounded into one',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(important: true, cadenceDays: 3),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);

      await pumpPage(tester);

      expect(reminders(tester), 'Every 3 days');
      expect(find.textContaining('Weekly'), findsNothing);
    },
  );

  testWidgets('a dormant or archived person wears the status pill; an active '
      'one wears the cadence fact instead', (tester) async {
    final statuses = <String, RelationshipStatus>{
      'Dormant': RelationshipStatus.dormant(
        id: 'st-d',
        createdAt: testDate,
        utcOffset: 0,
      ),
      'Archived': RelationshipStatus.archived(
        id: 'st-r',
        createdAt: testDate,
        utcOffset: 0,
      ),
    };
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    for (final entry in statuses.entries) {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(important: true, status: entry.value),
      );

      await pumpPage(tester);

      expect(pill(tester, 'person-pill-status').label, entry.key);
      expect(find.byKey(const ValueKey('person-pill-cadence')), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }

    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(important: true, cadenceDays: 7),
    );
    await pumpPage(tester);

    expect(find.byKey(const ValueKey('person-pill-status')), findsNothing);
    expect(find.text('Active'), findsNothing);
    expect(pill(tester, 'person-pill-cadence').label, 'On track');
    expect(reminders(tester), 'Weekly');
  });

  testWidgets('an empty timeline says what can go on it, naming the '
      'person', (
    tester,
  ) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Nothing here yet. Speak after you talk to Sis, or add a note, a '
        'task or photos.',
      ),
      findsOneWidget,
    );
    // An unimportant person in no category is offered one where the
    // category goes, and has no status pill: the offer card says *no
    // reminders* once, with the fix.
    expect(find.text('Set category'), findsOneWidget);
    expect(find.byKey(const ValueKey('person-pill-status')), findsNothing);
  });

  testWidgets('says the person is no longer tracked when the id is gone — '
      'a synced delete is not an error', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => null,
    );

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(find.text('This person is no longer tracked.'), findsOneWidget);
    expect(find.text('Error'), findsNothing);
  });

  testWidgets('a failed read says the page did not load and offers Try '
      'again, which reads the person again', (tester) async {
    // Every read fails — Riverpod's own retries included — until the
    // database is back.
    var databaseBack = false;
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((
      _,
    ) async {
      if (!databaseBack) throw Exception('db gone');
      return null;
    });

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('person-page-load-failed')),
      findsOneWidget,
    );
    expect(find.text("This person's page didn't load."), findsOneWidget);
    expect(find.byType(DesignSystemSpinner), findsNothing);

    databaseBack = true;
    await tester.tap(find.byKey(const ValueKey('person-page-retry')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('person-page-load-failed')),
      findsNothing,
    );
    expect(find.text('This person is no longer tracked.'), findsOneWidget);
  });

  testWidgets('a page with no person still has its way back', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => null,
    );
    final beamedTo = <String>[];
    beamToNamedOverride = beamedTo.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.pumpWidget(
      buildPage(mediaQueryData: const MediaQueryData(size: Size(1400, 900))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('person-page-state-back')));
    expect(beamedTo, ['/people']);

    // Opened from elsewhere, it leads back there.
    await tester.pumpWidget(buildPage(onBack: () => beamedTo.add('there')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('person-page-state-back')));
    expect(beamedTo.last, 'there');
  });

  testWidgets("the menu's edit beams to the person's editor page", (
    tester,
  ) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(cadenceDays: 14),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    final beamedTo = <String>[];
    beamToNamedOverride = beamedTo.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('person-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('person-menu-edit')));
    await tester.pumpAndSettle();

    expect(beamedTo, ['/people/rel-1/edit']);
  });

  testWidgets(
    'delete action confirms, cascades through the repository, and beams '
    'back to the list',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.deleteRelationship('rel-1'),
      ).thenAnswer((_) async => true);

      final beamedTo = <String>[];
      beamToNamedOverride = beamedTo.add;
      addTearDown(() => beamToNamedOverride = null);

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      await openDelete(tester);

      // Confirmation modal names the person; nothing deleted before consent.
      expect(find.text('Delete Anna?'), findsOneWidget);
      verifyNever(() => mockRepository.deleteRelationship(any()));

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      verify(() => mockRepository.deleteRelationship('rel-1')).called(1);
      // The cascade's agent leg fires exactly once (ADR 0059 Decision 7).
      verify(
        () => mockAgentService.handleRelationshipDeleted('rel-1'),
      ).called(1);
      // ...and its reminder leg (ADR 0037 §5). This cannot be left to the
      // next Phase A tick: destroying the agent is what stops those ticks, so
      // an alarm armed weeks ago would otherwise still fire, naming someone
      // the user deleted.
      verify(() => mockReminders.clearFor('rel-1')).called(1);
      expect(beamedTo, ['/people']);
    },
  );

  testWidgets(
    'a failed agent teardown never fails the delete the user watched '
    'succeed',
    (tester) async {
      when(
        () => mockRepository.getRelationshipById('rel-1'),
      ).thenAnswer((_) async => relationship());
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.deleteRelationship('rel-1'),
      ).thenAnswer((_) async => true);
      when(
        () => mockAgentService.handleRelationshipDeleted(any()),
      ).thenAnswer((_) async => throw StateError('agent db closed'));

      final beamedTo = <String>[];
      beamToNamedOverride = beamedTo.add;
      addTearDown(() => beamToNamedOverride = null);

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();
      await openDelete(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(beamedTo, ['/people']);
    },
  );

  testWidgets(
    'delete shows an error toast when the repository returns false',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.deleteRelationship('rel-1'),
      ).thenAnswer((_) async => false);

      final beamedTo = <String>[];
      beamToNamedOverride = beamedTo.add;
      addTearDown(() => beamToNamedOverride = null);

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      await openDelete(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not delete this person. Please try again.'),
        findsOne,
      );
      // Crucially: no navigation away from a person who still exists.
      expect(beamedTo, isEmpty);
      expect(find.text('Anna'), findsOneWidget);
    },
  );

  testWidgets(
    'delete shows an error toast when the repository throws',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.deleteRelationship('rel-1'),
      ).thenThrow(Exception('db locked'));

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      await openDelete(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not delete this person. Please try again.'),
        findsOne,
      );
    },
  );

  testWidgets(
    'the page ends in the sticky action bar — the mic and + — and no '
    'floating button',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);

      await pumpPage(tester);

      expect(find.byType(RelationshipActionBar), findsOneWidget);
      expect(find.byKey(RelationshipActionBar.addKey), findsOne);
      expect(find.byKey(RelationshipActionBar.micKey), findsOne);
      expect(find.byType(FloatingActionButton), findsNothing);
      // The page's own Scaffold — the one docking the bar.
      expect(
        tester
            .widget<Scaffold>(
              find
                  .ancestor(
                    of: find.byType(RelationshipActionBar),
                    matching: find.byType(Scaffold),
                  )
                  .first,
            )
            .extendBody,
        isTrue,
        reason: 'the glass strip blurs the body scrolling under it',
      );
    },
  );

  testWidgets('the mic records about the person in the bar itself — no '
      'sheet until the take is saved', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    final session = MockRecordingSession();
    when(
      () => session.start(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
        transcriptionHandledByCaller: any(
          named: 'transcriptionHandledByCaller',
        ),
      ),
    ).thenAnswer((_) => Completer<String?>().future);

    await pumpPage(
      tester,
      overrides: [recordingSessionProvider.overrideWithValue(session)],
    );
    await tester.tap(find.byKey(RelationshipActionBar.micKey));
    await tester.pump();

    verify(
      () => session.start(
        linkedId: 'rel-1',
        categoryId: any(named: 'categoryId'),
        transcriptionHandledByCaller: true,
      ),
    ).called(1);
    expect(find.byType(PersonCaptureFlowView), findsNothing);
  });

  group('a person with a whole timeline, on a phone', () {
    const phone = Size(390, 2400);
    Metadata at(String id, DateTime from, {DateTime? to, bool? starred}) =>
        Metadata(
          id: id,
          createdAt: from,
          updatedAt: from,
          dateFrom: from,
          dateTo: to ?? from,
          starred: starred,
        );
    final coffee = JournalEntity.event(
      meta: at(
        'meeting-1',
        DateTime(2026, 8, 16, 15),
        to: DateTime(2026, 8, 16, 17),
      ),
      data: const EventData(
        title: 'Coffee at the ice garden',
        stars: 0,
        status: EventStatus.planned,
      ),
    );
    final note = JournalEntity.journalEntry(
      meta: at('note-1', DateTime(2026, 8, 13, 9)),
      entryText: const EntryText(plainText: 'Ask about the sled race.'),
    );
    final pinned = JournalEntity.journalEntry(
      meta: at('pinned-1', DateTime(2026, 3, 2), starred: true),
      entryText: const EntryText(plainText: 'Met at the ice summit.'),
    );

    late List<String> beamed;

    Future<void> pumpTimeline(
      WidgetTester tester, {
      int more = 0,
      List<Override> overrides = const [],
    }) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer(
        (_) async => [
          checkIn('check-1', narrative: 'Planned the summer trip.'),
          checkIn('check-2', narrative: 'Quick hello.'),
          for (var i = 0; i < more; i++) checkIn('more-$i'),
        ],
      );
      beamed = [];
      beamToNamedOverride = beamed.add;
      addTearDown(() => beamToNamedOverride = null);
      setTestSurfaceSize(tester, phone);
      await pumpPage(
        tester,
        overrides: overrides,
        timelineEntries: [coffee, note, pinned],
        mediaQueryData: const MediaQueryData(size: phone),
      );
    }

    /// Whether the Events tab can take the user to an event's page.
    Override eventsReachable({required bool reachable}) {
      final nav = MockNavService();
      when(() => nav.canBeamTo('/events/meeting-1')).thenReturn(reachable);
      return navServiceProvider.overrideWithValue(nav);
    }

    testWidgets('Before you talk leads with the next meeting, which opens '
        "the event's own page", (tester) async {
      await pumpTimeline(
        tester,
        overrides: [eventsReachable(reachable: true)],
      );

      final meeting = find.byKey(const ValueKey('person-next-meeting'));
      final title = find.descendant(
        of: meeting,
        matching: find.text('Coffee at the ice garden'),
      );
      expect(title, findsOneWidget);
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('person-next-meeting-when')),
            )
            .data,
        'Sun 16 Aug 15:00',
      );
      expect(
        tester.getTopLeft(meeting).dy,
        lessThan(
          tester
              .getTopLeft(
                find.byKey(const ValueKey('relationship-briefing-card')),
              )
              .dy,
        ),
      );

      // A way into the meeting, and it says so under a pointer.
      final tokens = tester.element(meeting).designTokens;
      await _hover(tester, meeting);
      expect(
        tester.widget<Text>(title).style?.color,
        tokens.colors.interactive.enabled,
      );

      await tester.tap(meeting);
      await tester.pump();
      expect(beamed, ['/events/meeting-1']);
    });

    testWidgets("an event's row on the timeline opens the event's own page", (
      tester,
    ) async {
      await pumpTimeline(
        tester,
        overrides: [eventsReachable(reachable: true)],
      );

      final row = find.descendant(
        of: find.byType(DesignSystemTimelineRow),
        matching: find.text('Coffee at the ice garden'),
      );
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(row);
      await tester.pump();

      expect(beamed, ['/events/meeting-1']);
    });

    testWidgets('with no Events tab to open it in, a meeting keeps its entry '
        'page', (tester) async {
      await pumpTimeline(
        tester,
        overrides: [eventsReachable(reachable: false)],
      );

      await tester.tap(find.byKey(const ValueKey('person-next-meeting')));
      await tester.pump();

      expect(beamed, ['/journal/meeting-1']);
    });

    testWidgets('a pinned note sits in About, out of the timeline, and opens '
        'in its sheet', (tester) async {
      await pumpTimeline(tester);

      // On a phone About is its heading until opened.
      await tester.tap(find.byKey(const ValueKey('person-about')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('person-about')),
          matching: find.text('Met at the ice summit.'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('person-timeline-row-pinned-1')),
        findsNothing,
      );

      await tester.tap(find.text('Met at the ice summit.'));
      await tester.pumpAndSettle();
      expect(find.text('Note about Sis'), findsOneWidget);
    });

    testWidgets('a filter narrows the timeline to its kind', (tester) async {
      // Enough history for the filters to be worth their row.
      await pumpTimeline(tester, more: 4);
      expect(
        find.byKey(const ValueKey('person-timeline-row-check-1')),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Notes'));
      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('person-timeline-row-note-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('person-timeline-row-check-1')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('person-timeline-row-meeting-1')),
        findsNothing,
      );
    });

    testWidgets('the desktop split keeps the page when another person is '
        "picked: the filter chosen for one person's history does not follow "
        'to the next', (tester) async {
      await pumpTimeline(tester, more: 4);
      await tester.ensureVisible(find.text('Notes'));
      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('person-timeline-row-check-1')),
        findsNothing,
      );

      // Another person, the same eight rows: the page state survives.
      when(
        () => mockRepository.getRelationshipById('rel-2'),
      ).thenAnswer((_) async => relationship());
      when(() => mockRepository.getCheckInsForRelationship('rel-2')).thenAnswer(
        (_) async => [
          checkIn('check-1', narrative: 'Planned the summer trip.'),
          checkIn('check-2', narrative: 'Quick hello.'),
          for (var i = 0; i < 4; i++) checkIn('more-$i'),
        ],
      );
      when(
        () => mockRepository.getLinkedTasks('rel-2'),
      ).thenAnswer((_) async => []);
      await withClock(Clock.fixed(now), () async {
        await tester.pumpWidget(
          buildPage(
            relationshipId: 'rel-2',
            timelineEntries: [coffee, note, pinned],
            mediaQueryData: const MediaQueryData(size: phone),
          ),
        );
        await tester.pumpAndSettle();
      });

      expect(
        find.byKey(const ValueKey('person-timeline-row-check-1')),
        findsOneWidget,
      );
    });

    testWidgets('a note on the timeline opens in its sheet, and + Add opens '
        'a blank one about the person', (tester) async {
      await pumpTimeline(tester);

      await tester.ensureVisible(find.text('Ask about the sled race.'));
      await tester.tap(find.text('Ask about the sled race.'));
      await tester.pumpAndSettle();
      expect(find.text('Note about Sis'), findsOneWidget);
      expect(
        find.widgetWithText(TextField, 'Ask about the sled race.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('person-note-cancel')));
      await tester.pumpAndSettle();

      await addFromMenu(tester, 'note');
      expect(find.text('Note about Sis'), findsOneWidget);
      expect(
        find.widgetWithText(TextField, 'Ask about the sled race.'),
        findsNothing,
      );
    });

    testWidgets('Retry on a voice note nothing transcribed asks for its words '
        "again, with the person's names and a summary", (tester) async {
      final stale = JournalEntity.journalAudio(
        meta: at('voice-stale', DateTime(2026, 8, 1, 9)),
        data: AudioData(
          dateFrom: DateTime(2026, 8, 1, 9),
          dateTo: DateTime(2026, 8, 1, 9, 1),
          audioFile: 'voice-stale.aac',
          audioDirectory: '/audio/',
          duration: const Duration(minutes: 1),
        ),
      ) as JournalAudio;
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      final transcription = StubCheckInTranscriptionService(
        gate: Completer<String?>(),
      );
      setTestSurfaceSize(tester, phone);
      await pumpPage(
        tester,
        timelineEntries: [stale],
        mediaQueryData: const MediaQueryData(size: phone),
        overrides: [
          checkInTranscriptionServiceProvider.overrideWithValue(transcription),
        ],
      );

      final retry = find.byKey(const ValueKey('transcript-retry-voice-stale'));
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump();

      expect(transcription.transcribeCalls, ['voice-stale']);
      expect(transcription.transcribePeople, ['rel-1']);
      expect(transcription.summarizeCalls, ['voice-stale']);
    });

    testWidgets("the last answer about a voice note's words marks the "
        'check-ins that hold it, and asks for its summary', (tester) async {
      final asked = correctedRecording(id: 'voice-asked');
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      final decisions = MockTranscriptCorrectionService();
      when(
        () => decisions.decide(
          audioId: 'voice-asked',
          correctionId: 'version',
          accept: false,
        ),
      ).thenAnswer((_) async => TranscriptCorrectionOutcome.settled);
      final transcription = StubCheckInTranscriptionService();
      setTestSurfaceSize(tester, phone);
      await pumpPage(
        tester,
        timelineEntries: [
          asked.copyWith(meta: at('voice-asked', DateTime(2026, 8, 1, 9))),
        ],
        mediaQueryData: const MediaQueryData(size: phone),
        overrides: [
          checkInTranscriptionServiceProvider.overrideWithValue(transcription),
          transcriptCorrectionServiceProvider.overrideWithValue(decisions),
        ],
      );

      final reject = find.descendant(
        of: find.byKey(const ValueKey('transcript-correction-version')),
        matching: find.byIcon(LottiIcons.close),
      );
      await tester.ensureVisible(reject);
      await tester.tap(reject);
      await tester.pump();

      expect(transcription.settledCalls, [
        (audioId: 'voice-asked', summarize: true),
      ]);
    });

    testWidgets('Sort this on a voice note opens Speak about the person on '
        'its words, not on the recorder', (tester) async {
      final voiceNote = JournalEntity.journalAudio(
        meta: at('voice-1', DateTime(2026, 8, 13, 9)),
        data: AudioData(
          dateFrom: DateTime(2026, 8, 13, 9),
          dateTo: DateTime(2026, 8, 13, 9, 1),
          audioFile: 'voice-1.aac',
          audioDirectory: '/audio/',
          duration: const Duration(minutes: 1),
        ),
        entryText: const EntryText(plainText: 'Coffee on Sunday.'),
      ) as JournalAudio;
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      setTestSurfaceSize(tester, phone);
      await pumpPage(
        tester,
        timelineEntries: [voiceNote],
        mediaQueryData: const MediaQueryData(size: phone),
        overrides: [
          personCaptureSorterProvider.overrideWithValue(
            PersonCaptureSorter(
              modelFor: (_) async => null,
              generate: ({
                required prompt,
                required systemMessage,
                required model,
                required categoryId,
              }) async => const [],
            ),
          ),
        ],
      );

      final sort = find.byKey(const ValueKey('person-sort-voice-1'));
      await tester.ensureVisible(sort);
      await tester.tap(sort);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final flow = tester.widget<PersonCaptureFlowView>(
        find.byType(PersonCaptureFlowView),
      );
      expect(flow.sortAgain, (
        audioId: 'voice-1',
        transcript: 'Coffee on Sunday.',
      ));
      expect(
        find.byKey(const ValueKey('check-in-inline-recorder')),
        findsNothing,
      );
    });

    testWidgets("+ Add pastes an image onto the timeline, through the photos' "
        'own trigger', (tester) async {
      final service = MockEntryCreationService();
      final trigger = MockPersonPhotoTimelineTrigger();
      when(
        () => service.pasteImage(
          any(),
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
          analysisTrigger: any(named: 'analysisTrigger'),
        ),
      ).thenAnswer((_) async {});
      await pumpTimeline(
        tester,
        overrides: [
          entryCreationServiceProvider.overrideWithValue(service),
          personPhotoTimelineTriggerProvider.overrideWithValue(trigger),
        ],
      );

      await withClock(
        Clock.fixed(now),
        () => addFromMenu(tester, 'pastePhoto'),
      );

      verify(
        () => service.pasteImage(
          any(),
          linkedId: 'rel-1',
          categoryId: relationship().meta.categoryId,
          // The plain link alone would leave the photo off the timeline.
          analysisTrigger: trigger,
        ),
      ).called(1);
    });

    testWidgets('+ Add puts a chosen video on the timeline', (tester) async {
      final importer = MockVideoImporter();
      final trigger = MockPersonPhotoTimelineTrigger();
      when(
        () => trigger.putOnTimeline(
          personId: any(named: 'personId'),
          entryId: any(named: 'entryId'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => importer.importForPlatform(
          any(),
          linkedId: 'rel-1',
          categoryId: any(named: 'categoryId'),
          onImported: any(named: 'onImported'),
        ),
      ).thenAnswer(
        (call) =>
            (call.namedArguments[#onImported] as Future<void> Function(String))(
              'fjord',
            ),
      );
      await pumpTimeline(
        tester,
        overrides: [
          videoImporterProvider.overrideWithValue(importer),
          personPhotoTimelineTriggerProvider.overrideWithValue(trigger),
        ],
      );

      await withClock(Clock.fixed(now), () => addFromMenu(tester, 'videos'));

      verify(
        () => trigger.putOnTimeline(personId: 'rel-1', entryId: 'fjord'),
      ).called(1);
    });

    testWidgets('+ Add plans a meeting with the person, in its own sheet', (
      tester,
    ) async {
      await pumpTimeline(tester);

      await withClock(
        Clock.fixed(now),
        () => addFromMenu(tester, 'meeting'),
      );

      expect(find.text('Plan a meeting with Sis'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Meet Sis'), findsOneWidget);
    });
  });

  testWidgets('with no way to reach them and no reminders, what follows '
      'stands one gap under the cover', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    await pumpPage(tester);

    final cover = find.byKey(const ValueKey('person-hero'));
    expect(find.byKey(const ValueKey('person-contact-row')), findsNothing);
    expect(find.byKey(const ValueKey('person-state-row')), findsNothing);
    expect(
      tester
              .getTopLeft(
                find.byKey(const ValueKey('person-block-briefing')),
              )
              .dy -
          tester.getBottomLeft(cover).dy,
      tester.element(cover).designTokens.spacing.step5,
    );
  });

  testWidgets('an overdue cadence is the way to plan the conversation '
      'it asks for', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(important: true, cadenceDays: 7),
    );
    final weeksAgo = DateTime(2026, 7, 30, 10);
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer(
      (_) async => [
        checkIn('check-1').copyWith(
          meta: meta('check-1').copyWith(dateFrom: weeksAgo, dateTo: weeksAgo),
        ),
      ],
    );

    await pumpPage(tester);
    final due = find.byKey(const ValueKey('person-pill-due'));
    expect(
      find.descendant(of: due, matching: find.text('8 days overdue')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: due, matching: find.byIcon(LottiIcons.chevronRight)),
      findsOneWidget,
    );

    await withClock(Clock.fixed(now), () async {
      await tester.tap(due);
      await tester.pumpAndSettle();
    });

    expect(find.text('Plan a meeting with Sis'), findsOneWidget);
  });

  group('a call just placed from this page', () {
    // Eleven minutes before `now`, the moment the user left for the dialer.
    final leftAt = DateTime(2026, 8, 14, 10, 19);
    final offer = find.byKey(const ValueKey('person-post-call-offer'));

    Future<FakePendingInteractionStore> pumpWithMarker(
      WidgetTester tester, {
      String markerFor = 'rel-1',
      List<CheckInEntry> checkIns = const [],
      MediaQueryData? mediaQueryData,
    }) async {
      when(() => mockRepository.getRelationshipById(any())).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => checkIns);
      final store = FakePendingInteractionStore((
        relationshipId: markerFor,
        interactionType: CheckInInteractionType.message,
        startedAt: leftAt,
      ));
      await pumpPage(
        tester,
        overrides: [pendingInteractionStoreProvider.overrideWithValue(store)],
        mediaQueryData: mediaQueryData,
      );
      return store;
    }

    testWidgets('is offered under the name, above the briefing — where the '
        'user lands coming back, not a screen of notes further down', (
      tester,
    ) async {
      // A phone: one column, so above means above.
      const phone = Size(390, 2400);
      setTestSurfaceSize(tester, phone);
      await pumpWithMarker(
        tester,
        mediaQueryData: const MediaQueryData(size: phone),
      );

      expect(offer, findsOneWidget);
      expect(
        tester.getTopLeft(offer).dy,
        lessThan(
          tester
              .getTopLeft(
                find.byKey(const ValueKey('relationship-briefing-card')),
              )
              .dy,
        ),
      );
    });

    testWidgets('Log check-in logs that interaction — channel, start and '
        'minutes — and the offer stops asking', (tester) async {
      final store = await pumpWithMarker(tester);

      await withClock(Clock.fixed(now), () async {
        await addFromMenu(tester, 'checkIn');
      });

      final form = tester.widget<CheckInCaptureForm>(
        find.byType(CheckInCaptureForm),
      );
      expect(form.prefilledInteractionType, CheckInInteractionType.message);
      expect(form.prefilledTime, leftAt);
      expect(form.prefilledDuration, const Duration(minutes: 11));
      expect(store.pending, isNull, reason: 'the marker was taken up');
      expect(offer, findsNothing);
    });

    testWidgets('a marker about someone else is neither used nor cleared', (
      tester,
    ) async {
      final store = await pumpWithMarker(tester, markerFor: 'rel-other');

      await addFromMenu(tester, 'checkIn');

      final form = tester.widget<CheckInCaptureForm>(
        find.byType(CheckInCaptureForm),
      );
      expect(form.prefilledTime, isNull);
      expect(form.prefilledDuration, isNull);
      expect(store.pending?.relationshipId, 'rel-other');
      expect(store.clearCount, 0);
    });
  });

  testWidgets('with no call pending, the composer starts from how the two '
      'last connected rather than always from In person', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => [checkIn('check-1')]);

    await pumpPage(
      tester,
      overrides: [
        pendingInteractionStoreProvider.overrideWithValue(
          FakePendingInteractionStore(),
        ),
      ],
    );
    await addFromMenu(tester, 'checkIn');

    final form = tester.widget<CheckInCaptureForm>(
      find.byType(CheckInCaptureForm),
    );
    // The fixture's one check-in was a call.
    expect(form.prefilledInteractionType, CheckInInteractionType.call);
    expect(form.prefilledTime, isNull);
  });

  testWidgets("on a phone, Talk to agent beams to the person's chat page", (
    tester,
  ) async {
    // Enrolled: the hero offers the agent only where there is one.
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(important: true),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    final beamedTo = <String>[];
    beamToNamedOverride = beamedTo.add;
    addTearDown(() => beamToNamedOverride = null);
    const phone = Size(390, 844);
    setTestSurfaceSize(tester, phone);

    await pumpPage(tester, mediaQueryData: const MediaQueryData(size: phone));
    await tester.tap(find.byKey(const ValueKey('person-talk-to-agent')));
    await tester.pump();

    expect(beamedTo, ['/people/rel-1/chat']);
  });

  testWidgets(
    'on desktop, Talk to agent opens the chat in the side sheet over the '
    'page instead of navigating',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(important: true),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      final beamedTo = <String>[];
      beamToNamedOverride = beamedTo.add;
      addTearDown(() => beamToNamedOverride = null);
      const desktop = Size(1400, 900);
      setTestSurfaceSize(tester, desktop);

      await pumpPage(
        tester,
        mediaQueryData: const MediaQueryData(size: desktop),
        overrides: [
          agentIdentityProvider.overrideWith((ref, agentId) async => null),
        ],
      );
      await tester.tap(find.byKey(const ValueKey('person-talk-to-agent')));
      await withClock(Clock.fixed(now), tester.pumpAndSettle);

      final pane = find.byType(RelationshipChatPane);
      expect(pane, findsOneWidget);
      expect(
        tester.getSize(pane).width,
        moreOrLessEquals(kAgentChatSheetWidth, epsilon: 1),
      );
      expect(tester.getTopRight(pane).dx, moreOrLessEquals(desktop.width));
      expect(beamedTo, isEmpty);
    },
  );

  testWidgets("the hero menu opens the person's agent internals", (
    tester,
  ) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(important: true),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    await pumpPage(
      tester,
      overrides: [
        agentIdentityProvider.overrideWith((ref, agentId) async => null),
        agentStateProvider.overrideWith((ref, agentId) async => null),
      ],
    );
    await tester.tap(find.byKey(const ValueKey('person-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('person-menu-internals')));
    await withClock(Clock.fixed(now), tester.pumpAndSettle);

    final panel = tester.widget<AgentInternalsPanel>(
      find.byType(AgentInternalsPanel),
    );
    expect(panel.agentId, relationshipAgentIdFor('rel-1'));
  });

  AgentIdentityEntity relationshipAgentIdentity(AgentLifecycle lifecycle) =>
      AgentDomainEntity.agent(
        id: relationshipAgentIdFor('rel-1'),
        agentId: relationshipAgentIdFor('rel-1'),
        kind: AgentKinds.relationshipAgent,
        displayName: 'Anna',
        lifecycle: lifecycle,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: 'state',
        config: const AgentConfig(),
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        vectorClock: null,
      ) as AgentIdentityEntity;

  testWidgets(
    'Talk to agent is hidden for a destroyed agent of an unenrolled person',
    (tester) async {
      // Destroy preserves the identity row for audit, and the chat pane
      // refuses anything but an active agent — so a button here led to
      // the "unavailable" screen (P2 on #4408).
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        // Unenrolled is the helper's default.
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);

      await pumpPage(
        tester,
        overrides: [
          agentIdentityProvider(relationshipAgentIdFor('rel-1')).overrideWith(
            (ref) async => relationshipAgentIdentity(AgentLifecycle.destroyed),
          ),
        ],
      );

      expect(find.byKey(const ValueKey('person-talk-to-agent')), findsNothing);
    },
  );

  testWidgets(
    'Talk to agent is hidden for a destroyed agent even while enrolled',
    (tester) async {
      // Pausing or destroying through the agent controls keeps the person
      // enrolled and the identity row present, and re-enrolment preserves
      // the lifecycle — a persistent state in which enrolment must not
      // stand in for a usable agent.
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(important: true),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);

      await pumpPage(
        tester,
        overrides: [
          agentIdentityProvider(relationshipAgentIdFor('rel-1')).overrideWith(
            (ref) async => relationshipAgentIdentity(AgentLifecycle.destroyed),
          ),
        ],
      );

      expect(find.byKey(const ValueKey('person-talk-to-agent')), findsNothing);
    },
  );

  testWidgets(
    'Talk to agent stays for an active agent after the person is unenrolled',
    (tester) async {
      // Unmarking stops the cadence but keeps the agent and its
      // conversation, and the hero is the only ordinary way back in.
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        // Unenrolled is the helper's default.
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);

      await pumpPage(
        tester,
        overrides: [
          agentIdentityProvider(relationshipAgentIdFor('rel-1')).overrideWith(
            (ref) async => relationshipAgentIdentity(AgentLifecycle.active),
          ),
        ],
      );

      expect(
        find.byKey(const ValueKey('person-talk-to-agent')),
        findsOneWidget,
      );
    },
  );

  testWidgets('on a phone, back pops the page', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const RelationshipDetailsPage(relationshipId: 'rel-1'),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        mediaQueryData: phoneMediaQueryData,
        overrides: [
          relationshipRepositoryProvider.overrideWithValue(mockRepository),
          personTimelineOverride(),
          // The action bar's record button watches the app-wide recorder.
          audioRecorderControllerProvider.overrideWith(
            FakeAudioRecorderController.new,
          ),
          relationshipAgentServiceProvider.overrideWithValue(mockAgentService),
          relationshipReminderServiceProvider.overrideWithValue(mockReminders),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(RelationshipDetailsPage), findsOneWidget);

    await tester.tap(find.byIcon(LottiIcons.chevronLeft));
    await tester.pumpAndSettle();

    expect(find.byType(RelationshipDetailsPage), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('on the desktop split, back clears the selection by beaming '
      'to the list', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    final beamedTo = <String>[];
    beamToNamedOverride = beamedTo.add;
    addTearDown(() => beamToNamedOverride = null);
    setTestSurfaceSize(tester, const Size(1280, 800));

    await pumpPage(
      tester,
      mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
    );
    await tester.tap(find.byIcon(LottiIcons.chevronLeft));
    await tester.pump();

    expect(beamedTo, ['/people']);
  });

  testWidgets('on a desktop-wide window the person sits on the left half '
      'and the timeline on the right, as on a goal page', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    setTestSurfaceSize(tester, const Size(1280, 800));

    await pumpPage(
      tester,
      mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
    );

    // Half and half, of the page's measure rather than the window.
    final timeline = find.byKey(const ValueKey('detail-split-timeline'));
    expect(tester.getTopLeft(timeline).dx, 1280 / 2);
    expect(tester.getSize(timeline).width, kEventsContentMaxWidth / 2);
    expect(
      find.descendant(
        of: timeline,
        matching: find.byKey(const ValueKey('person-timeline-heading')),
      ),
      findsOneWidget,
    );
    // One cover over both, and nothing of either column above its edge.
    final cover = tester.getRect(find.byKey(const ValueKey('person-hero')));
    expect(cover.center.dx, 1280 / 2);
    expect(cover.width, greaterThan(kEventsContentMaxWidth / 2));
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('person-timeline-heading')))
          .dy,
      greaterThan(cover.bottom),
    );
    // What to know about the person stays in their own column.
    final briefing = find.byKey(const ValueKey('relationship-briefing-card'));
    expect(briefing, findsOneWidget);
    expect(find.descendant(of: timeline, matching: briefing), findsNothing);
    expect(tester.getTopRight(briefing).dx, lessThan(1280 / 2));
    // The bar docks under the person's column, as a goal's does under the
    // goal's, never over the timeline.
    expect(
      tester.getTopRight(find.byKey(const ValueKey('person-action-add'))).dx,
      lessThan(1280 / 2),
    );
  });

  testWidgets('on a wide pane the page keeps the width of an event page, '
      'centred, and on a phone it fills the window', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    const wide = Size(2000, 1000);
    setTestSurfaceSize(tester, wide);
    await pumpPage(tester, mediaQueryData: const MediaQueryData(size: wide));

    final split = tester.getRect(find.byType(DetailSplitView));
    expect(split.width, kEventsContentMaxWidth);
    expect(split.center.dx, wide.width / 2);
    expect(split.height, wide.height);

    const phone = Size(390, 844);
    setTestSurfaceSize(tester, phone);
    await pumpPage(tester, mediaQueryData: const MediaQueryData(size: phone));
    expect(find.byType(DetailSplitView), findsNothing);
    expect(
      tester.getSize(find.byType(CustomScrollView).first).width,
      phone.width,
    );
  });

  testWidgets(
    "check-in topics ride the row's caption line as words, not as a row of "
    'pills competing with the words of the check-in',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer(
        (_) async => [
          checkIn('check-1', topics: ['design tokens', 'Figma']),
        ],
      );

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      expect(checkInFooter(tester), 'design tokens · Figma');
      expect(
        tester.widgetList<DsPill>(find.byType(DsPill)).map((p) => p.label),
        isNot(contains('Figma')),
      );
      expect(
        find.byType(Chip),
        findsNothing,
        reason: 'topics were the last Material Chip on the check-in row',
      );
    },
  );

  testWidgets("+ Add's check-in opens the capture sheet for this person", (
    tester,
  ) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    when(
      () => mockRepository.createCheckIn(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
      ),
    ).thenAnswer((_) async => checkIn('check-new'));

    // The capture sheet is taller than the default 800x600 surface, so its
    // Save button would sit off-screen and never receive the tap.
    setTestSurfaceSize(tester, const Size(1000, 1400));

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await addFromMenu(tester, 'checkIn');

    // Create mode, titled for logging rather than editing — straight onto
    // the composer, no choice sheet first.
    expect(find.byKey(const ValueKey('check-in-narrative')), findsOneWidget);
    expect(find.text('Edit check-in'), findsNothing);

    // A few words, then the pinned bar: reachable without scrolling.
    await tester.enterText(
      find.byKey(const ValueKey('check-in-narrative')),
      'Words.',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('check-in-save')));
    await tester.pumpAndSettle();

    // The sheet saved against this page's relationship, not some other id.
    final data =
        verify(
              () => mockRepository.createCheckIn(
                data: captureAny(named: 'data'),
                entryText: any(named: 'entryText'),
                dateFrom: any(named: 'dateFrom'),
                dateTo: any(named: 'dateTo'),
              ),
            ).captured.single
            as CheckInData;
    expect(data.relationshipId, 'rel-1');
  });

  testWidgets('each interaction type gets its own glyph on the check-in row', (
    tester,
  ) async {
    // The check-in log is a lazy sliver: all five rows must fit the
    // viewport at once for one-pass glyph assertions.
    setTestSurfaceSize(tester, const Size(1000, 1400));
    const glyphs = {
      CheckInInteractionType.inPerson: LottiIcons.people,
      CheckInInteractionType.call: LottiIcons.call,
      CheckInInteractionType.videoCall: LottiIcons.video,
      CheckInInteractionType.message: LottiIcons.chat,
      CheckInInteractionType.other: LottiIcons.forum,
    };

    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(() => mockRepository.getCheckInsForRelationship('rel-1')).thenAnswer(
      (_) async => [
        for (final type in glyphs.keys)
          CheckInEntry(
            meta: meta('check-${type.name}'),
            data: CheckInData(
              relationshipId: 'rel-1',
              interactionType: type,
            ),
          ),
      ],
    );

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    for (final entry in glyphs.entries) {
      // Scoped to the rows: the hero's Talk to agent wears the chat glyph too.
      expect(
        find.descendant(
          of: find.byType(DesignSystemTimelineRow),
          matching: find.byIcon(entry.value),
        ),
        findsOneWidget,
        reason: '${entry.key} row glyph',
      );
    }
  });

  // A check-in holds a timeline of its own now (ADR 0062): the row opens
  // it; editing the check-in's details is one tap further, from there.
  testWidgets('tapping a check-in row opens that check-in', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer(
      (_) async => [
        checkIn('check-1', narrative: 'Planned the summer trip.'),
      ],
    );
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Planned the summer trip.'));
    await tester.pumpAndSettle();

    expect(navigated, ['/people/rel-1/check-ins/check-1']);
  });

  testWidgets("the person's channels are the header's verbs — the values "
      'stay off the page', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(
        contactChannels: const [
          ContactChannel(
            type: ContactChannelType.email,
            value: 'anna@example.com',
            label: 'Personal',
          ),
          ContactChannel(
            type: ContactChannelType.mobile,
            value: '+49 151 1234567',
          ),
        ],
      ),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(
      buildPage(
        overrides: [
          contactLauncherProvider.overrideWithValue(FakeContactLauncher()),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('person-contact-row'));
    for (final action in ['call', 'message', 'email']) {
      expect(
        find.descendant(
          of: row,
          matching: find.byKey(ValueKey('person-contact-$action')),
        ),
        findsOneWidget,
        reason: action,
      );
    }
    // A number on the page is a thing to read aloud over a shoulder; the
    // verbs are what the page is for.
    expect(find.text('anna@example.com'), findsNothing);
    expect(find.text('+49 151 1234567'), findsNothing);
  });

  testWidgets(
    "a person's tasks are rows on their timeline",
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
        (_) async => [task('task-1')],
      );

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('person-timeline-row-task-1')),
          matching: find.text('Prepare the call'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('tapping a linked task beams to the task', (tester) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
      (_) async => [task('task-1')],
    );

    final beamedTo = <String>[];
    beamToNamedOverride = beamedTo.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Prepare the call'));
    await tester.pumpAndSettle();

    expect(beamedTo, ['/tasks/task-1']);
  });

  testWidgets('uses the localized fallback for an untitled linked task', (
    tester,
  ) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
      (_) async => [task('task-1', title: '')],
    );

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(find.text('(untitled)'), findsOneWidget);

    await tester.longPress(
      find.byKey(const ValueKey('person-timeline-row-task-1')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Unlink “(untitled)”? The task itself is not deleted.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'unlink asks for confirmation and removes the link on consent',
    (tester) async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
      when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
        (_) async => [task('task-1')],
      );
      when(
        () => mockRepository.unlinkTask(
          relationshipId: 'rel-1',
          taskId: 'task-1',
        ),
      ).thenAnswer((_) async => true);

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      await tester.longPress(
        find.byKey(const ValueKey('person-timeline-row-task-1')),
      );
      await tester.pumpAndSettle();

      // Nothing removed before consent; the modal names the task.
      expect(
        find.textContaining('Prepare the call'),
        findsWidgets,
      );
      verifyNever(
        () => mockRepository.unlinkTask(
          relationshipId: any(named: 'relationshipId'),
          taskId: any(named: 'taskId'),
        ),
      );

      await tester.tap(find.text('Unlink Task'));
      await tester.pumpAndSettle();

      verify(
        () => mockRepository.unlinkTask(
          relationshipId: 'rel-1',
          taskId: 'task-1',
        ),
      ).called(1);
    },
  );

  testWidgets('unlink surfaces an error when the removal fails', (
    tester,
  ) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
      (_) async => [task('task-1')],
    );
    when(
      () => mockRepository.unlinkTask(
        relationshipId: 'rel-1',
        taskId: 'task-1',
      ),
    ).thenAnswer((_) async => false);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.longPress(
      find.byKey(const ValueKey('person-timeline-row-task-1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlink Task'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't unlink the task. Please try again."), findsOne);
  });

  testWidgets('unlink surfaces an error when the repository throws', (
    tester,
  ) async {
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(),
    );
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);
    when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
      (_) async => [task('task-1')],
    );
    when(
      () => mockRepository.unlinkTask(
        relationshipId: 'rel-1',
        taskId: 'task-1',
      ),
    ).thenThrow(Exception('database unavailable'));

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.longPress(
      find.byKey(const ValueKey('person-timeline-row-task-1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlink Task'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't unlink the task. Please try again."), findsOne);
  });

  group('link task picker -', () {
    late MockJournalDb mockDb;
    late MockFts5Db mockFts5Db;

    setUp(() {
      mockDb = testServices.journalDb;
      mockFts5Db = MockFts5Db();
      when(
        () => mockDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => [task('task-2', title: 'Send the photos')]);
      when(
        () => anyMatchIds(mockFts5Db),
      ).thenAnswer((_) async => const <String>[]);

      getIt.registerSingleton<Fts5Db>(mockFts5Db);

      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship(),
      );
      when(
        () => mockRepository.getCheckInsForRelationship('rel-1'),
      ).thenAnswer((_) async => []);
    });

    tearDown(() async {
      await getIt.unregister<Fts5Db>();
    });

    Future<void> pickTask(WidgetTester tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();
      await addFromMenu(tester, 'task');
      await tester.tap(find.text('Send the photos'));
      await tester.pumpAndSettle();
    }

    testWidgets('links the picked task and closes the picker', (tester) async {
      when(
        () => mockRepository.linkTask(
          relationshipId: 'rel-1',
          taskId: 'task-2',
        ),
      ).thenAnswer((_) async => true);

      await pickTask(tester);

      verify(
        () => mockRepository.linkTask(
          relationshipId: 'rel-1',
          taskId: 'task-2',
        ),
      ).called(1);
      expect(find.text('Send the photos'), findsNothing);
      expect(
        find.text('Could not link the task. Please try again.'),
        findsNothing,
      );
    });

    testWidgets(
      'surfaces an error when the link write changes no row — a silent '
      'close would read as a link that worked',
      (tester) async {
        when(
          () => mockRepository.linkTask(
            relationshipId: 'rel-1',
            taskId: 'task-2',
          ),
        ).thenAnswer((_) async => false);

        await pickTask(tester);

        expect(
          find.text('Could not link the task. Please try again.'),
          findsOne,
        );
      },
    );

    testWidgets('surfaces an error when the link repository throws', (
      tester,
    ) async {
      when(
        () => mockRepository.linkTask(
          relationshipId: 'rel-1',
          taskId: 'task-2',
        ),
      ).thenThrow(Exception('database unavailable'));

      await pickTask(tester);

      expect(
        find.text('Could not link the task. Please try again.'),
        findsOne,
      );
    });

    // The picker offers a create row once the query matches nothing, and
    // feeds whatever it creates back through the same pick callback that
    // links it. These cover what the page contributes to that: what the task
    // is created *as*, and that creating and linking stay one act.
    group('create task from the query -', () {
      late MockPersistenceLogic mockPersistence;
      late MockProjectRepository mockProjects;
      late MockTaskAgentService mockTaskAgents;

      final createdTask = task(
        'new-task',
        title: 'Buy flowers',
        categoryId: 'cat-1',
      );

      setUp(() {
        mockPersistence = MockPersistenceLogic();
        mockProjects = MockProjectRepository();
        mockTaskAgents = MockTaskAgentService();

        // This person lives in a category; a task created here inherits it.
        when(
          () => mockRepository.getRelationshipById('rel-1'),
        ).thenAnswer((_) async => relationship(categoryId: 'cat-1'));
        // The shared create path reads the person back to inherit privacy.
        when(
          () => mockDb.journalEntityById('rel-1'),
        ).thenAnswer((_) async => relationship(categoryId: 'cat-1'));
        when(() => mockCache.getCategoryById(any())).thenReturn(null);
        // A person holds no project, so the inheritance the shared create
        // path attempts finds nothing. Stubbed rather than left to throw
        // inside a catch that would hide a real failure here.
        when(
          () => mockProjects.inheritProjectFromTask(
            sourceTaskId: any(named: 'sourceTaskId'),
            newTaskId: any(named: 'newTaskId'),
          ),
        ).thenAnswer((_) async => false);
        when(
          () => mockRepository.linkTask(
            relationshipId: 'rel-1',
            taskId: 'new-task',
          ),
        ).thenAnswer((_) async => true);
      });

      List<Override> creationOverrides() => [
        persistenceLogicProvider.overrideWithValue(mockPersistence),
        projectRepositoryProvider.overrideWithValue(mockProjects),
        taskAgentServiceProvider.overrideWithValue(mockTaskAgents),
      ];

      /// Answers the task write with [result], ignoring what it was asked.
      void stubWrite(Task? result) {
        when(
          () => mockPersistence.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
            private: any(named: 'private'),
          ),
        ).thenAnswer((_) async => result);
      }

      /// Answers the write with [createdTask] and records the arguments, so a
      /// test can assert on the task that was created rather than on the mock
      /// call alone.
      Map<Symbol, dynamic> captureWrite() {
        final captured = <Symbol, dynamic>{};
        when(
          () => mockPersistence.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
            private: any(named: 'private'),
          ),
        ).thenAnswer((invocation) async {
          captured.addAll(invocation.namedArguments);
          return createdTask;
        });
        return captured;
      }

      /// Opens the person's task picker, types [query] — which matches
      /// nothing here — and taps the create row that appears.
      Future<void> createFromQuery(
        WidgetTester tester, {
        String query = 'Buy flowers',
      }) async {
        await tester.pumpWidget(
          buildPage(overrides: creationOverrides()),
        );
        await tester.pumpAndSettle();
        await addFromMenu(tester, 'task');
        await tester.enterText(find.byType(TextField), query);
        await tester.pump(entityPickerSearchDebounce);
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('link-picker-create')));
        await tester.pumpAndSettle();
      }

      testWidgets(
        'the query becomes the title, so the task is never nameless',
        (tester) async {
          final written = captureWrite();

          await createFromQuery(tester);

          expect((written[#data] as TaskData).title, 'Buy flowers');
        },
      );

      testWidgets('the new task lands in the category the person is in', (
        tester,
      ) async {
        final written = captureWrite();

        await createFromQuery(tester);

        expect(written[#categoryId], 'cat-1');
      });

      testWidgets('a person with no category leaves the task uncategorized', (
        tester,
      ) async {
        when(
          () => mockRepository.getRelationshipById('rel-1'),
        ).thenAnswer((_) async => relationship());
        final written = captureWrite();

        await createFromQuery(tester);

        expect(written[#categoryId], isNull);
      });

      testWidgets('no plain link is written — the relationship edge is the '
          'only one', (tester) async {
        final written = captureWrite();

        await createFromQuery(tester);

        // A linkedId here would leave a basic link beside the typed one,
        // which this page would then have to unpick.
        expect(written[#linkedId], isNull);
        verify(
          () => mockRepository.linkTask(
            relationshipId: 'rel-1',
            taskId: 'new-task',
          ),
        ).called(1);
      });

      testWidgets('a private person gets a private task', (tester) async {
        when(() => mockDb.journalEntityById('rel-1')).thenAnswer(
          (_) async => relationship(categoryId: 'cat-1', private: true),
        );
        final written = captureWrite();

        await createFromQuery(tester);

        expect(written[#private], isTrue);
      });

      testWidgets('a public person does not make the task private', (
        tester,
      ) async {
        final written = captureWrite();

        await createFromQuery(tester);

        expect(written[#private], isNull);
      });

      testWidgets('creating links the task and closes the picker', (
        tester,
      ) async {
        stubWrite(createdTask);

        await createFromQuery(tester);

        verify(
          () => mockRepository.linkTask(
            relationshipId: 'rel-1',
            taskId: 'new-task',
          ),
        ).called(1);
        // The picker is gone: its search field went with it.
        expect(find.byType(TextField), findsNothing);
        expect(
          find.text('Could not link the task. Please try again.'),
          findsNothing,
        );
      });

      testWidgets('a write that returns nothing links nothing and keeps the '
          'picker open', (tester) async {
        stubWrite(null);

        await createFromQuery(tester);

        verifyNever(
          () => mockRepository.linkTask(
            relationshipId: any(named: 'relationshipId'),
            taskId: any(named: 'taskId'),
          ),
        );
        // Still on the picker, so the user can retype or pick something else
        // instead of landing back on the page with nothing to show for it.
        expect(find.byType(TextField), findsOneWidget);
      });

      testWidgets('a link that changes no row still reports the failure after '
          'a create', (tester) async {
        stubWrite(createdTask);
        when(
          () => mockRepository.linkTask(
            relationshipId: 'rel-1',
            taskId: 'new-task',
          ),
        ).thenAnswer((_) async => false);

        await createFromQuery(tester);

        expect(
          find.text('Could not link the task. Please try again.'),
          findsOne,
        );
      });

      testWidgets('the created task gets the default agent of its category, '
          'like every other create flow', (tester) async {
        stubWrite(createdTask);
        when(() => mockCache.getCategoryById('cat-1')).thenReturn(
          CategoryTestUtils.createTestCategory(
            id: 'cat-1',
            defaultTemplateId: 'tmpl-1',
            defaultProfileId: 'prof-1',
          ),
        );
        when(
          () => mockTaskAgents.createTaskAgent(
            taskId: any(named: 'taskId'),
            templateId: any(named: 'templateId'),
            profileId: any(named: 'profileId'),
            setupOrigin: any(named: 'setupOrigin'),
            setupOriginEntityId: any(named: 'setupOriginEntityId'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
            awaitContent: any(named: 'awaitContent'),
            automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
          ),
        ).thenThrow(StateError('not asserted on the identity result'));

        await createFromQuery(tester);

        verify(
          () => mockTaskAgents.createTaskAgent(
            taskId: 'new-task',
            templateId: 'tmpl-1',
            profileId: 'prof-1',
            setupOrigin: AgentInferenceSetupOrigin.categorySnapshot,
            setupOriginEntityId: 'cat-1',
            allowedCategoryIds: {'cat-1'},
            awaitContent: any(named: 'awaitContent'),
            automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
          ),
        ).called(1);
      });

      testWidgets('a write that throws links nothing and keeps the picker '
          'open', (tester) async {
        when(
          () => mockPersistence.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
            private: any(named: 'private'),
          ),
        ).thenThrow(Exception('database unavailable'));

        await createFromQuery(tester);

        verifyNever(
          () => mockRepository.linkTask(
            relationshipId: any(named: 'relationshipId'),
            taskId: any(named: 'taskId'),
          ),
        );
        expect(find.byType(TextField), findsOneWidget);
      });

      testWidgets('a picker dismissed mid-write still links the task it just '
          'created', (tester) async {
        // Holds the write open so the picker can be closed while it is still
        // in flight — the race that would otherwise leave a created task
        // unlinked and unannounced.
        final write = Completer<Task?>();
        when(
          () => mockPersistence.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
            private: any(named: 'private'),
          ),
        ).thenAnswer((_) => write.future);

        await tester.pumpWidget(
          buildPage(overrides: creationOverrides()),
        );
        await tester.pumpAndSettle();
        await addFromMenu(tester, 'task');
        await tester.enterText(find.byType(TextField), 'Buy flowers');
        await tester.pump(entityPickerSearchDebounce);
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('link-picker-create')));
        await tester.pump();

        // Gone before the write lands.
        await tester.tap(find.byIcon(LottiIcons.close));
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsNothing);

        write.complete(createdTask);
        await tester.pumpAndSettle();

        verify(
          () => mockRepository.linkTask(
            relationshipId: 'rel-1',
            taskId: 'new-task',
          ),
        ).called(1);
      });

      testWidgets('a link that fails after the dismissal is still reported on '
          'the page', (tester) async {
        final write = Completer<Task?>();
        when(
          () => mockPersistence.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
            private: any(named: 'private'),
          ),
        ).thenAnswer((_) => write.future);
        when(
          () => mockRepository.linkTask(
            relationshipId: 'rel-1',
            taskId: 'new-task',
          ),
        ).thenThrow(Exception('database unavailable'));

        await tester.pumpWidget(
          buildPage(overrides: creationOverrides()),
        );
        await tester.pumpAndSettle();
        await addFromMenu(tester, 'task');
        await tester.enterText(find.byType(TextField), 'Buy flowers');
        await tester.pump(entityPickerSearchDebounce);
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('link-picker-create')));
        await tester.pump();
        await tester.tap(find.byIcon(LottiIcons.close));
        await tester.pumpAndSettle();

        write.complete(createdTask);
        await tester.pumpAndSettle();

        // The picker is gone, but the page is back — and it is the page that
        // has to say the link never landed.
        expect(
          find.text('Could not link the task. Please try again.'),
          findsOne,
        );
      });

      testWidgets('a category without a default template creates no agent', (
        tester,
      ) async {
        stubWrite(createdTask);
        when(
          () => mockCache.getCategoryById('cat-1'),
        ).thenReturn(CategoryTestUtils.createTestCategory(id: 'cat-1'));

        await createFromQuery(tester);

        verifyNever(
          () => mockTaskAgents.createTaskAgent(
            taskId: any(named: 'taskId'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
          ),
        );
      });
    });
  });

  testWidgets('a notification-triggered reload keeps the rendered detail on '
      'screen — the no-flash house rule, pinned', (tester) async {
    final updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    when(
      () => mockNotifications.updateStream,
    ).thenAnswer((_) => updates.stream);
    var calls = 0;
    final second = Completer<RelationshipEntry?>();
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((_) {
      calls++;
      if (calls == 1) {
        return Future.syncValue(relationship());
      }
      return second.future;
    });
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();
    expect(find.text('Anna'), findsOneWidget);

    updates.add({'rel-1'});
    await tester.pump();
    await tester.pump();

    // Mid-refetch: the rendered detail must stay, with no loading shell. The
    // page's spinner is the design system's; a check for Material's would
    // pass whatever the page did.
    expect(calls, 2, reason: 'the refetch fired');
    expect(find.text('Anna'), findsOneWidget);
    expect(find.byType(DesignSystemSpinner), findsNothing);
    expect(find.byType(PersonTimelineSliver), findsOneWidget);

    second.complete(relationship());
    await tester.pumpAndSettle();
    expect(find.text('Anna'), findsOneWidget);
  });

  testWidgets('a check-in with notes for next time lands without rebuilding '
      'the page under the reader: the blocks below it keep their elements', (
    tester,
  ) async {
    final updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    when(
      () => mockNotifications.updateStream,
    ).thenAnswer((_) => updates.stream);
    // Each read builds the person afresh, as the database does: the same
    // channels, never the same list.
    when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
      (_) async => relationship(
        important: true,
        contactChannels: [
          const ContactChannel(
            type: ContactChannelType.mobile,
            value: '+49 151 1234567',
          ),
        ],
      ),
    );
    final older = checkIn('ci-old', narrative: 'Coffee in July.');
    var checkIns = [older];
    when(
      () => mockRepository.getCheckInsForRelationship('rel-1'),
    ).thenAnswer((_) async => checkIns);
    // A phone: the blocks share one list with the timeline.
    const phone = Size(390, 2400);
    setTestSurfaceSize(tester, phone);
    await pumpPage(
      tester,
      mediaQueryData: const MediaQueryData(size: phone),
      overrides: [
        contactLauncherProvider.overrideWithValue(FakeContactLauncher()),
      ],
    );

    Element block(Key key) => tester.element(find.byKey(key));
    const briefingKey = ValueKey('person-block-briefing');
    const olderRowKey = ValueKey('person-timeline-row-ci-old');
    const callKey = ValueKey('person-contact-call');
    final briefing = block(briefingKey);
    final olderRow = block(olderRowKey);
    final call = block(callKey);
    expect(find.byKey(const ValueKey('person-block-brief')), findsNothing);

    // The check-in arrives with something to bring up next time, so the
    // brief card appears above the agent's card, and its row above the
    // older one.
    checkIns = [
      checkIn('ci-new', attention: 'Ask about the sled race.'),
      older,
    ];
    await withClock(Clock.fixed(now), () async {
      updates.add({'rel-1', checkInNotification, 'ci-new'});
      await tester.pumpAndSettle();
    });

    expect(find.byKey(const ValueKey('person-block-brief')), findsOne);
    expect(find.byKey(const ValueKey('person-timeline-row-ci-new')), findsOne);
    // Matched by key at their new places rather than torn down and built
    // again: a rebuilt card loses what the reader opened, a rebuilt row
    // re-resolves its photos — the flicker after every check-in.
    expect(identical(block(briefingKey), briefing), isTrue);
    expect(identical(block(olderRowKey), olderRow), isTrue);
    // The verbs under the name too: the reload hands the header a fresh copy
    // of the person, and a row that took that for new channels emptied
    // itself and asked the platform again on every write.
    expect(identical(block(callKey), call), isTrue);
  });
}

/// Puts a mouse over [target] and settles, so hover styling shows.
Future<void> _hover(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(target));
  await tester.pumpAndSettle();
}
