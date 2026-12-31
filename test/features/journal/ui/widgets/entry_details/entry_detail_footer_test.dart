import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/editor_db.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/duration_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/entry_detail_footer.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/widgets/misc/map_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fake_entry_controller.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../test_utils/material_ui_finders.dart';
import '../../../../../widget_test_utils.dart';
import '../../../../../widgets/map/map_test_utils.dart';

/// Fake controller that resolves to an [EntryState] with a `null` entry, used
/// to exercise the footer's empty-state (`SizedBox.shrink`) branch.
class _NullEntryController extends EntryController {
  @override
  Future<EntryState?> build() {
    final value = EntryState.saved(
      entryId: id,
      entry: null,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
      formKey: GlobalKey<FormBuilderState>(),
    );
    state = AsyncData(value);
    return SynchronousFuture(value);
  }
}

void main() {
  group('EntryDetailFooter', () {
    final mockTimeService = MockTimeService();
    final mockPersistenceLogic = MockPersistenceLogic();
    final mockEditorDb = MockEditorDb();
    final mockEditorStateService = MockEditorStateService();
    final mockJournalDb = MockJournalDb();

    setUpAll(() async {
      await getIt.reset();
      final mockUpdateNotifications = MockUpdateNotifications();
      registerFallbackValue(FakeEntryText());
      registerFallbackValue(FakeQuillController());

      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );

      getIt
        ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
        ..registerSingleton<JournalDb>(mockJournalDb)
        ..registerSingleton<TimeService>(mockTimeService)
        ..registerSingleton<EditorDb>(mockEditorDb)
        ..registerSingleton<EditorStateService>(mockEditorStateService)
        ..registerSingleton<PersistenceLogic>(mockPersistenceLogic);

      when(
        () => mockEditorStateService.entryWasSaved(
          id: any(named: 'id'),
          lastSaved: any(named: 'lastSaved'),
          controller: any(named: 'controller'),
        ),
      ).thenAnswer(
        (_) async {},
      );

      when(
        () => mockPersistenceLogic.updateJournalEntityText(
          any(),
          any(),
          any(),
        ),
      ).thenAnswer(
        (_) async => true,
      );

      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );

      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      when(
        mockTimeService.getStream,
      ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([]));

      when(
        () => mockEditorStateService.getUnsavedStream(
          any(),
          any(),
        ),
      ).thenAnswer(
        (_) => Stream<bool>.fromIterable([false]),
      );
    });

    tearDownAll(() async {
      await getIt.reset();
    });

    testWidgets('map is invisible when not set in cubit', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailFooter(
            entryId: testTextEntry.meta.id,
            linkedFrom: null,
          ),
        ),
      );
      // Render-only assertion: a bounded pump flushes the async entry
      // controller without waiting on unrelated animations.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      final mapFinder = find.byType(FlutterMap);
      expect(mapFinder, findsNothing);

      // showMap defaults to false, so the map's Visibility child is not built.
      expect(find.byType(MapWidget), findsNothing);
    });

    testWidgets('time record button is not shown for older entry', (
      WidgetTester tester,
    ) async {
      when(
        mockTimeService.getStream,
      ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([]));

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailFooter(
            entryId: testTextEntry.meta.id,
            linkedFrom: null,
          ),
        ),
      );
      // Render-only assertion: bounded pump instead of pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));

      final recordIconFinder = find.byIcon(LottiIconsFilled.circle);
      expect(recordIconFinder, findsNothing);
    });

    testWidgets('time record button is tappable', (WidgetTester tester) async {
      final fixedNow = DateTime(2024, 3, 15, 10, 30);
      await withClock(Clock.fixed(fixedNow), () async {
        when(
          mockTimeService.getStream,
        ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([]));

        final recentDate = fixedNow;

        final testEntry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            dateFrom: recentDate,
            dateTo: recentDate,
          ),
        );

        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testEntry);

        Future<void> mockStartTimer() => mockTimeService.start(testEntry, null);
        when(mockStartTimer).thenAnswer((_) async {});

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailFooter(
              entryId: testTextEntry.meta.id,
              linkedFrom: null,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final recordIconFinder = find.byIcon(LottiIconsFilled.circle);
        final stopIconFinder = find.byIcon(LottiIconsFilled.square);
        expect(recordIconFinder, findsOneWidget);
        expect(stopIconFinder, findsNothing);

        // At rest the duration renders humanized: "Duration: 0m".
        final durationZeroFinder = find.textContaining('0m');
        expect(durationZeroFinder, findsOneWidget);

        await tester.tap(recordIconFinder);
        await tester.pumpAndSettle();

        verify(mockStartTimer).called(1);
      });
    });

    testWidgets('time record stop button is tappable', (
      WidgetTester tester,
    ) async {
      final testDate = DateTime(2024, 3, 15, 10, 30);

      final testEntry = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(
          dateFrom: testDate.subtract(const Duration(seconds: 5)),
          dateTo: testDate,
        ),
      );

      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testEntry);

      when(
        mockTimeService.getStream,
      ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([testEntry]));

      // The save writes the end with the text, then stops this entry's
      // timer — the one running — without writing the end again.
      when(mockTimeService.getCurrent).thenReturn(testEntry);
      Future<void> mockStopTimer() => mockTimeService.stop(persistEnd: false);
      when(mockStopTimer).thenAnswer((_) async {});

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailFooter(
            entryId: testTextEntry.meta.id,
            linkedFrom: null,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final recordIconFinder = find.byIcon(LottiIconsFilled.circle);
      final stopIconFinder = find.byIcon(LottiIconsFilled.square);
      expect(recordIconFinder, findsNothing);
      expect(stopIconFinder, findsOneWidget);

      // Rendered as the labeled value line "Duration: 00:00:05".
      final durationZeroFinder = find.textContaining('00:00:05');
      expect(durationZeroFinder, findsOneWidget);

      await tester.tap(stopIconFinder);
      await tester.pumpAndSettle();

      verify(mockStopTimer).called(1);
    });

    testWidgets('shows the DurationWidget and carries no save action', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailFooter(
            entryId: testTextEntryNoGeo.meta.id,
            linkedFrom: null,
          ),
          overrides: [
            entryControllerProvider(testTextEntryNoGeo.meta.id).overrideWith(
              () => FakeEntryController(testTextEntryNoGeo),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));

      // A JournalEntry renders the DurationWidget. Saving now lives in the
      // editor toolbar, so the footer never renders a Save action.
      expect(find.byType(DurationWidget), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('map child is built and visible when showMap is true', (
      tester,
    ) async {
      // Use a geolocation-free entry so MapWidget short-circuits to a Center
      // and never instantiates FlutterMap (which would attempt tile fetches).
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailFooter(
            entryId: testTextEntryNoGeo.meta.id,
            linkedFrom: null,
          ),
          overrides: [
            entryControllerProvider(testTextEntryNoGeo.meta.id).overrideWith(
              () => FakeEntryController(testTextEntryNoGeo, showMap: true),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));

      // With showMap true the footer renders the map (it is conditionally
      // built — `if (showMap)` — rather than wrapped in a Visibility).
      final mapFinder = find.byType(MapWidget);
      expect(mapFinder, findsOneWidget);
      // No geolocation -> no FlutterMap (no network tile loading).
      expect(find.byType(FlutterMap), findsNothing);
    });

    group('the place under the map', () {
      Future<void> pumpPlace(
        WidgetTester tester,
        Stream<List<String>> place, {
        bool showMap = true,
      }) async {
        when(
          () => mockJournalDb.watchPlace(testTextEntry.meta.id),
        ).thenAnswer((_) => place);
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailFooter(
              entryId: testTextEntry.meta.id,
              linkedFrom: null,
            ),
            overrides: [
              mapTilesOverride(),
              entryControllerProvider(testTextEntry.meta.id).overrideWith(
                () => FakeEntryController(testTextEntry, showMap: showMap),
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 10));
      }

      testWidgets('names it, from the town to the country, once it is known', (
        tester,
      ) async {
        final place = StreamController<List<String>>();
        addTearDown(place.close);
        await pumpPlace(tester, place.stream);
        expect(find.byType(FlutterMap), findsOneWidget);
        expect(find.byIcon(LottiIcons.location), findsNothing);

        place.add(['Ushuaia', 'Tierra del Fuego', 'Argentina']);
        await tester.pump();
        await tester.pump();

        final names = find.text('Ushuaia, Tierra del Fuego, Argentina');
        expect(
          tester.getTopLeft(names).dy,
          greaterThan(tester.getBottomLeft(find.byType(FlutterMap)).dy),
        );
        expect(find.byIcon(LottiIcons.location), findsOneWidget);
        expect(
          findMaterialTooltip(
            'Place names: GeoNames, CC BY 4.0\n'
            'Borders: Overture Maps, OpenStreetMap, ODbL',
          ),
          findsOneWidget,
        );
      });

      testWidgets('says nothing near no town', (tester) async {
        await pumpPlace(tester, Stream.value(const []));
        expect(find.byType(FlutterMap), findsOneWidget);
        expect(find.byIcon(LottiIcons.location), findsNothing);
      });

      testWidgets('is hidden with the map', (tester) async {
        await pumpPlace(tester, Stream.value(['Ushuaia']), showMap: false);
        expect(find.text('Ushuaia'), findsNothing);
      });
    });

    testWidgets('renders nothing when the entry is null', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailFooter(
            entryId: testTextEntryNoGeo.meta.id,
            linkedFrom: null,
          ),
          overrides: [
            entryControllerProvider(testTextEntryNoGeo.meta.id).overrideWith(
              _NullEntryController.new,
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));

      // The footer short-circuits to SizedBox.shrink, so none of its content
      // widgets are present.
      expect(find.byType(DurationWidget), findsNothing);
      expect(find.byType(MapWidget), findsNothing);
    });
  });
}
