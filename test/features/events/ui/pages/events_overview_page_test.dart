import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/active_filter_chip.dart';
import 'package:lotti/features/design_system/components/headers/tab_section_header.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_task_filter_sheet.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/state/events_controller.dart';
import 'package:lotti/features/events/state/events_list_density_controller.dart';
import 'package:lotti/features/events/ui/pages/events_overview_page.dart';
import 'package:lotti/features/events/ui/widgets/event_card.dart';
import 'package:lotti/features/events/ui/widgets/event_tile.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

CategoryDefinition _category(String id, String name, String color) =>
    CategoryDefinition(
      id: id,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      name: name,
      vectorClock: null,
      private: false,
      active: true,
      color: color,
    );

JournalEvent _event(
  String id,
  DateTime date, {
  required String title,
  String categoryId = 'friends',
  EventStatus status = EventStatus.completed,
}) => JournalEvent(
  meta: Metadata(
    id: id,
    createdAt: date,
    updatedAt: date,
    dateFrom: date,
    dateTo: date,
    categoryId: categoryId,
  ),
  data: EventData(title: title, stars: 0, status: status),
);

void main() {
  late MockJournalDb db;
  late MockEntitiesCacheService cache;
  late MockUpdateNotifications updateNotifications;
  late MockPersistenceLogic persistence;

  final categories = <String, CategoryDefinition>{
    'friends': _category('friends', 'Friends', '#E91E63'),
    'work': _category('work', 'Work', '#2196F3'),
  };

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(<bool>[]);
    registerFallbackValue(<int>[]);
    registerFallbackValue(
      const EventData(status: EventStatus.tentative, title: '', stars: 0),
    );
    registerFallbackValue(const EntryText(plainText: ''));
  });

  setUp(() async {
    await getIt.reset();
    db = MockJournalDb();
    cache = MockEntitiesCacheService();
    updateNotifications = MockUpdateNotifications();
    persistence = MockPersistenceLogic();

    when(
      () => updateNotifications.updateStream,
    ).thenAnswer((_) => const Stream<Set<String>>.empty());
    when(
      () => db.linksFromIds(any()),
    ).thenReturn(MockSelectable<LinkedDbEntry>([]));
    when(() => cache.showPrivateEntries).thenReturn(true);
    when(() => cache.sortedCategories).thenReturn(categories.values.toList());
    when(
      () => cache.getCategoryById(any()),
    ).thenAnswer((inv) => categories[inv.positionalArguments.first as String?]);

    getIt
      ..registerSingleton<JournalDb>(db)
      ..registerSingleton<EntitiesCacheService>(cache)
      ..registerSingleton<UpdateNotifications>(updateNotifications)
      ..registerSingleton<PersistenceLogic>(persistence)
      ..registerSingleton<Directory>(Directory.systemTemp);
  });

  tearDown(() async {
    beamToNamedOverride = null;
    await getIt.reset();
  });

  /// Pages over [all] honoring offset/limit + category filter, like the real DB.
  void stubPaged(List<JournalEvent> all, {Future<void>? after}) {
    when(
      () => db.getJournalEntities(
        types: any(named: 'types'),
        ids: any(named: 'ids'),
        starredStatuses: any(named: 'starredStatuses'),
        privateStatuses: any(named: 'privateStatuses'),
        flaggedStatuses: any(named: 'flaggedStatuses'),
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((invocation) async {
      await after;
      final limit = invocation.namedArguments[#limit] as int;
      final offset = invocation.namedArguments[#offset] as int? ?? 0;
      final categoryIds =
          invocation.namedArguments[#categoryIds] as Set<String>?;
      final filtered = categoryIds == null
          ? all
          : all.where((e) => categoryIds.contains(e.meta.categoryId)).toList();
      if (offset >= filtered.length) return <JournalEntity>[];
      final end = (offset + limit).clamp(0, filtered.length);
      return filtered.sublist(offset, end);
    });
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    Size size = const Size(1280, 900),
  }) async {
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: getItServiceOverrides(),
        child: makeTestableWidget2(
          const EventsOverviewPage(),
          mediaQueryData: MediaQueryData(size: size),
        ),
      ),
    );
    // Let the async controller build resolve (query + cover resolution).
    await tester.pump();
    await tester.pump();
  }

  Future<void> openFilter(WidgetTester tester) async {
    await tester.tap(find.byIcon(LottiIcons.filter));
    await tester.pumpAndSettle();
  }

  /// Picks [option] on the sheet's [page] and returns to its overview.
  Future<void> pick(WidgetTester tester, String page, String option) async {
    await tester.tap(
      find.byKey(ValueKey('design-system-task-filter-field-$page')),
    );
    await tester.pumpAndSettle();
    tester
        .widget<DesignSystemSelectionRow>(
          find.byKey(ValueKey('design-system-filter-selection-option-$option')),
        )
        .onTap!();
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  }

  Future<void> apply(WidgetTester tester) async {
    await tester.tap(
      find.byKey(const ValueKey('design-system-task-filter-apply')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the switch shows photo tiles and remembers it', (tester) async {
    final settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    getIt.registerSingleton<SettingsDb>(settings);
    stubPaged([_event('hike', DateTime(2024, 5, 3), title: 'Hike')]);
    await pumpPage(tester);
    expect(find.byType(EventCard), findsOneWidget);

    await tester.tap(find.byTooltip('Photo tiles'));
    await tester.pump();

    expect(find.byType(EventCard), findsNothing);
    expect(find.byType(EventTile), findsOneWidget);
    verify(
      () => settings.saveSettingsItem(eventsListCompactSettingsKey, 'false'),
    ).called(1);
  });

  testWidgets('shows a loading indicator before events arrive', (tester) async {
    final completer = Completer<List<JournalEntity>>();
    when(
      () => db.getJournalEntities(
        types: any(named: 'types'),
        ids: any(named: 'ids'),
        starredStatuses: any(named: 'starredStatuses'),
        privateStatuses: any(named: 'privateStatuses'),
        flaggedStatuses: any(named: 'flaggedStatuses'),
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) => completer.future);

    await tester.pumpWidget(
      ProviderScope(
        child: makeTestableWidget2(const EventsOverviewPage()),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(const []);
    await tester.pump();
  });

  testWidgets('shows an error indicator when the query fails', (tester) async {
    when(
      () => db.getJournalEntities(
        types: any(named: 'types'),
        ids: any(named: 'ids'),
        starredStatuses: any(named: 'starredStatuses'),
        privateStatuses: any(named: 'privateStatuses'),
        flaggedStatuses: any(named: 'flaggedStatuses'),
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenThrow(Exception('boom'));

    await pumpPage(tester);

    expect(find.byIcon(LottiIcons.error), findsOneWidget);
  });

  testWidgets('groups events into Upcoming + year sections with cards', (
    tester,
  ) async {
    stubPaged([
      _event('future', DateTime(2099, 7), title: 'Event future'),
      _event(
        'past',
        DateTime(2020, 3),
        title: 'Event past',
        categoryId: 'work',
      ),
    ]);

    await pumpPage(tester);

    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('2020'), findsOneWidget);
    expect(find.text('Event future'), findsOneWidget);
    expect(find.text('Event past'), findsOneWidget);
    // Nothing narrows the list yet: no filter chips, a resting funnel.
    expect(find.byType(ActiveFilterChip), findsNothing);
  });

  testWidgets('splits Upcoming from past by the injected clock', (
    tester,
  ) async {
    // Both events sit in the real past; only the pinned clock makes the
    // August one upcoming.
    stubPaged([
      _event('summit', DateTime(2026, 8, 3, 14), title: 'Europa summit'),
      _event('launch', DateTime(2026, 6, 2), title: 'Launch review'),
    ]);

    await withClock(Clock.fixed(DateTime(2026, 7, 17, 12)), () async {
      await pumpPage(tester);
    });

    expect(find.text('Upcoming'), findsOneWidget);
    // Ahead, the weekday and the hour are the question; behind, the day is.
    expect(
      find.textContaining('Mon, 3 Aug · 2:00\u00A0'),
      findsOneWidget,
    );
    expect(find.text('2 Jun'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Europa summit')).dy,
      lessThan(tester.getTopLeft(find.text('2026')).dy),
      reason: 'the upcoming event sits above the year section',
    );
    expect(
      tester.getTopLeft(find.text('Launch review')).dy,
      greaterThan(tester.getTopLeft(find.text('2026')).dy),
    );
  });

  testWidgets('a date leaves the year to its heading, which stays in view', (
    tester,
  ) async {
    stubPaged([
      for (var day = 28; day > 0; day--)
        _event('e$day', DateTime(2020, 3, day), title: 'Event $day'),
    ]);
    await pumpPage(tester, size: const Size(390, 844));
    expect(find.text('28 Mar'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pump();
    expect(find.text('Events').hitTestable(), findsNothing);
    expect(find.text('2020').hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(find.text('2020')).dy, lessThan(48));

    // Scrolling back a little brings search and filters, not the whole way up.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(
      find.byKey(tabSectionHeaderFiltersKey).hitTestable(),
      findsOneWidget,
    );
    expect(find.text('28 Mar').hitTestable(), findsNothing);
    expect(
      tester.getTopLeft(find.text('2020')).dy,
      greaterThan(
        tester.getBottomLeft(find.byKey(tabSectionHeaderFiltersKey)).dy,
      ),
    );
  });

  testWidgets('an archive of nothing but cancelled events is not called '
      'empty', (tester) async {
    stubPaged([
      _event(
        'off',
        DateTime(2020, 4),
        title: 'Picnic',
        status: EventStatus.cancelled,
      ),
      _event(
        'off-2',
        DateTime(2099),
        title: 'Gala',
        status: EventStatus.cancelled,
      ),
    ]);
    await pumpPage(tester);
    expect(find.text('No events yet'), findsNothing);
    // Nothing to clear, but one tap to them.
    expect(find.text('Clear all'), findsNothing);
    await tester.tap(find.text('2 cancelled'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Picnic'), findsOneWidget);
    expect(find.text('Gala'), findsOneWidget);
  });

  testWidgets('how soon it is follows the day while the page stays open', (
    tester,
  ) async {
    var now = DateTime(2026, 7, 17, 23);
    stubPaged([_event('a', DateTime(2026, 7, 18, 18), title: 'Gala')]);
    await withClock(Clock(() => now), () async {
      await pumpPage(tester);
      expect(find.text('Tomorrow'), findsOneWidget);

      now = DateTime(2026, 7, 18, 0, 0, 1);
      await tester.pump(const Duration(hours: 1, seconds: 1));
      await tester.pump();
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Tomorrow'), findsNothing);
    });
  });

  testWidgets('says how soon an event is, for a week ahead', (tester) async {
    final now = DateTime(2026, 7, 17, 12);
    stubPaged([
      _event('a', DateTime(2026, 7, 17, 18), title: 'Tonight'),
      _event('b', DateTime(2026, 7, 18, 8), title: 'Next'),
      _event('c', DateTime(2026, 7, 23, 8), title: 'Six days on'),
      _event('d', DateTime(2026, 7, 24, 18), title: 'A week on'),
      _event('e', DateTime(2026, 7, 17, 9), title: 'This morning'),
      _event(
        'f',
        DateTime(2026, 7, 19, 9),
        title: 'Put off',
        status: EventStatus.postponed,
      ),
    ]);
    await withClock(Clock.fixed(now), () => pumpPage(tester));

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('In 6 days'), findsOneWidget);
    // Nothing to get ready for.
    expect(find.text('Put off'), findsOneWidget);
    expect(find.text('In 2 days'), findsNothing);
    expect(find.text('In 7 days'), findsNothing);
  });

  testWidgets('typing in the search field narrows the list', (tester) async {
    stubPaged([
      _event('future', DateTime(2099, 7), title: 'Marathon'),
      _event('past', DateTime(2020, 3), title: 'Launch gala'),
    ]);

    await pumpPage(tester);
    await tester.enterText(find.byType(TextField), 'GALA');
    await tester.pump();
    await tester.pump();

    expect(find.text('Launch gala'), findsOneWidget);
    expect(find.text('Marathon'), findsNothing);

    await tester.tap(find.byIcon(LottiIcons.closeCircled));
    await tester.pump();
    await tester.pump();

    expect(find.text('Marathon'), findsOneWidget);
    expect(find.text('Launch gala'), findsOneWidget);
  });

  testWidgets('a search matching nothing offers to clear it', (tester) async {
    stubPaged([_event('past', DateTime(2020, 3), title: 'Launch gala')]);

    await pumpPage(tester);
    await tester.enterText(find.byType(TextField), 'wedding');
    await tester.pump();
    await tester.pump();

    expect(find.text('No matching events'), findsOneWidget);

    await tester.tap(find.widgetWithText(DesignSystemButton, 'Clear all'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Launch gala'), findsOneWidget);
    expect(find.text('No matching events'), findsNothing);
    // The field follows the cleared query rather than keeping stale text.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      isEmpty,
    );
  });

  testWidgets(
    'the filter narrows by category, and its chip removes the narrowing',
    (tester) async {
      stubPaged([
        _event('future', DateTime(2099, 7), title: 'Event future'),
        _event(
          'past',
          DateTime(2020, 3),
          title: 'Event past',
          categoryId: 'work',
        ),
      ]);

      await pumpPage(tester);
      await openFilter(tester);
      await pick(tester, 'category', 'work');
      await apply(tester);

      // Only the Work (past) event remains; the chip names the narrowing.
      expect(find.text('Event past'), findsOneWidget);
      expect(find.text('Event future'), findsNothing);
      final chip = tester.widget<ActiveFilterChip>(
        find.byType(ActiveFilterChip),
      );
      expect(chip.label, 'Work');
      expect(chip.accentColor, const Color(0xFF2196F3));

      await tester.tap(find.byType(ActiveFilterChip));
      await tester.pump();
      await tester.pump();

      expect(find.byType(ActiveFilterChip), findsNothing);
      expect(find.text('Event future'), findsOneWidget);
    },
  );

  testWidgets('filtering to Unassigned shows a chip that takes it back', (
    tester,
  ) async {
    stubPaged([
      _event('loose', DateTime(2020, 3), title: 'Loose', categoryId: ''),
      _event('work', DateTime(2020, 4), title: 'Filed', categoryId: 'work'),
    ]);

    await pumpPage(tester);
    await openFilter(tester);
    await pick(tester, 'category', '');
    await apply(tester);

    expect(
      tester.widget<ActiveFilterChip>(find.byType(ActiveFilterChip)).label,
      'Unassigned',
    );
    expect(find.text('Loose'), findsOneWidget);
    expect(find.text('Filed'), findsNothing);

    await tester.tap(find.byType(ActiveFilterChip));
    await tester.pumpAndSettle();
    expect(find.byType(ActiveFilterChip), findsNothing);
    expect(find.text('Filed'), findsOneWidget);
  });

  testWidgets('finds what is still to complete and what has no final report, '
      'and takes each back', (tester) async {
    stubPaged([
      _event('told', DateTime(2020, 5), title: 'Told'),
      _event('untold', DateTime(2020, 4), title: 'Untold'),
      _event(
        'open',
        DateTime(2020, 3),
        title: 'Open',
        status: EventStatus.planned,
      ),
      _event(
        'off',
        DateTime(2020, 2),
        title: 'Called off',
        status: EventStatus.cancelled,
      ),
    ]);
    when(db.getHolderIdsOfClosedDocuments).thenAnswer((_) async => {'told'});
    List<String> shown() => [
      for (final title in ['Told', 'Untold', 'Open', 'Called off'])
        if (find.text(title).evaluate().isNotEmpty) title,
    ];
    List<String> chips() => [
      for (final chip in tester.widgetList<ActiveFilterChip>(
        find.byType(ActiveFilterChip),
      ))
        chip.label,
    ];

    await pumpPage(tester);
    await openFilter(tester);
    await tester.tap(find.text('Without a final report'));
    await tester.pump();
    await apply(tester);
    expect(shown(), ['Untold', 'Open']);

    await openFilter(tester);
    await pick(tester, 'status', EventsFilter.toCompleteId);
    await pick(tester, 'status', 'completed');
    await apply(tester);
    expect(chips(), [
      'Still to complete',
      'Completed',
      'Without a final report',
    ]);
    expect(shown(), ['Untold', 'Open']);

    await tester.tap(find.widgetWithText(ActiveFilterChip, 'Completed'));
    await tester.pumpAndSettle();
    expect(shown(), ['Open']);

    await tester.tap(
      find.widgetWithText(ActiveFilterChip, 'Without a final report'),
    );
    await tester.pumpAndSettle();
    expect(chips(), ['Still to complete']);

    await tester.tap(
      find.widgetWithText(ActiveFilterChip, 'Still to complete'),
    );
    await tester.pumpAndSettle();
    expect(chips(), isEmpty);
    expect(shown(), ['Told', 'Untold', 'Open']);
  });

  testWidgets('cancelled events are left out until asked for, by their '
      'status or by name', (tester) async {
    stubPaged([
      _event('on', DateTime(2020, 5), title: 'Gala'),
      _event(
        'off',
        DateTime(2020, 4),
        title: 'Picnic',
        status: EventStatus.cancelled,
      ),
    ]);
    await pumpPage(tester);
    expect(find.text('Gala'), findsOneWidget);
    expect(find.text('Picnic'), findsNothing);

    // The year says that it leaves one out, and a tap lists it.
    await tester.tap(find.text('1 cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Gala'), findsNothing);
    expect(find.text('Picnic'), findsOneWidget);
    expect(find.text('1 cancelled'), findsNothing);

    // So does the filter, where picking nothing is a choice of its own.
    await openFilter(tester);
    await pick(tester, 'status', 'none-selected');
    await apply(tester);
    expect(find.byType(ActiveFilterChip), findsNothing);
    expect(find.text('Picnic'), findsNothing);

    await openFilter(tester);
    await pick(tester, 'status', 'cancelled');
    await apply(tester);
    expect(find.text('Gala'), findsNothing);
    expect(find.text('Picnic'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActiveFilterChip, 'Cancelled'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'picn');
    await tester.pumpAndSettle();
    expect(find.text('Picnic'), findsOneWidget);
  });

  testWidgets('the sheet starts from the filter asked for, also while its list '
      'still loads', (tester) async {
    stubPaged([_event('told', DateTime(2020, 5), title: 'Told')]);
    await pumpPage(tester);
    await openFilter(tester);
    await pick(tester, 'status', 'completed');
    await apply(tester);

    // Taking the chip back asks for a list that does not arrive.
    final pending = Completer<void>();
    stubPaged([], after: pending.future);
    await tester.tap(find.byType(ActiveFilterChip));
    await openFilter(tester);

    expect(
      tester
          .widget<DesignSystemTaskFilterSheet>(
            find.byType(DesignSystemTaskFilterSheet),
          )
          .state
          .statusField!
          .selectedIds,
      isEmpty,
    );
    pending.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('filters that match nothing say so, and are cleared at once', (
    tester,
  ) async {
    stubPaged([_event('told', DateTime(2020, 5), title: 'Told')]);
    when(db.getHolderIdsOfClosedDocuments).thenAnswer((_) async => {'told'});

    await pumpPage(tester);
    await openFilter(tester);
    await pick(tester, 'status', 'completed');
    await tester.tap(find.text('Without a final report'));
    await tester.pump();
    await apply(tester);
    expect(find.text('No matching events'), findsOneWidget);
    expect(find.text('Told'), findsNothing);

    await tester.tap(find.widgetWithText(DesignSystemButton, 'Clear all'));
    await tester.pumpAndSettle();
    expect(find.byType(ActiveFilterChip), findsNothing);
    expect(find.text('Told'), findsOneWidget);
  });

  testWidgets('opening an event card beams to its detail route', (
    tester,
  ) async {
    final beamed = <String>[];
    beamToNamedOverride = beamed.add;
    stubPaged([_event('future', DateTime(2099, 7), title: 'Event future')]);

    await pumpPage(tester);
    await tester.tap(find.text('Event future'));
    await tester.pump();

    expect(beamed, ['/events/future']);
  });

  testWidgets('the New event button creates an event and beams to it', (
    tester,
  ) async {
    final beamed = <String>[];
    beamToNamedOverride = beamed.add;
    stubPaged([_event('past', DateTime(2020, 3), title: 'Event past')]);
    when(
      () => persistence.createEventEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer(
      (_) async => _event('new-1', DateTime(2026), title: 'New'),
    );

    await pumpPage(tester);
    await tester.tap(find.text('New event'));
    await tester.pump();
    await tester.pump();

    verify(
      () => persistence.createEventEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).called(1);
    expect(beamed, ['/events/new-1']);
  });

  testWidgets('the launcher dock action creates an event and beams to it', (
    tester,
  ) async {
    final beamed = <String>[];
    beamToNamedOverride = beamed.add;
    stubPaged(const []);
    when(
      () => persistence.createEventEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer(
      (_) async => _event('new-2', DateTime(2026), title: 'New'),
    );

    await pumpPage(tester);
    final action = eventsTabDockAction(
      tester.element(find.byType(EventsOverviewPage)),
    );
    // A bare glyph: the page's title already says what it adds.
    expect(action.worded, isFalse);
    expect(action.label, 'New event');
    action.onPressed();
    await tester.pump();
    await tester.pump();

    expect(beamed, ['/events/new-2']);
  });
}
