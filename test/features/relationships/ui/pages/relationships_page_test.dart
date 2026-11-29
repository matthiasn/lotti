import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/navigation/resizable_divider.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/state/pane_width_controller.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/relationships/model/imported_contact.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/service/contacts_service.dart';
import 'package:lotti/features/relationships/service/pending_interaction_store.dart';
import 'package:lotti/features/relationships/service/person_capture_sorter.dart';
import 'package:lotti/features/relationships/state/person_capture_providers.dart';
import 'package:lotti/features/relationships/ui/pages/relationship_details_page.dart';
import 'package:lotti/features/relationships/ui/pages/relationships_page.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/features/relationships/ui/widgets/check_in_detail_view.dart';
import 'package:lotti/features/relationships/ui/widgets/people_list_row.dart';
import 'package:lotti/features/relationships/ui/widgets/people_summary_card.dart';
import 'package:lotti/features/relationships/ui/widgets/person_capture_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_chat_pane.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../helpers/check_in_speech_fakes.dart';
import '../../helpers/fake_pending_interaction_store.dart';
import '../../helpers/person_timeline_fakes.dart';

/// Counts pushes so a test can tell which navigator a route landed on.
class _RecordingNavigatorObserver extends NavigatorObserver {
  int pushes = 0;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // The observer sees the host route itself; only later pushes count.
    if (previousRoute != null) pushes++;
  }
}

/// A contacts service that reports the platform as supported, so the import
/// action renders, and refuses everything else — the import screen under it
/// is not what these tests are about.
class _SupportedContactsService implements ContactsService {
  @override
  bool get isSupported => true;
  @override
  Future<ContactsAccess> requestReadAccess() async => ContactsAccess.denied;
  @override
  Future<ImportedContact?> pickSingle() async => null;
  @override
  Future<List<ImportedContact>> readAll() async => const [];
  @override
  Future<ImportedContact?> readById(String id) async => null;
  @override
  Future<void> openSystemSettings() async {}
}

void main() {
  final testDate = DateTime(2026, 8, 13, 10, 30);

  late MockRelationshipRepository mockRepository;
  late MockUpdateNotifications mockNotifications;

  RelationshipListItem item(
    String id, {
    required String title,
    bool important = false,
    int? cadenceDays,
    DateTime? lastCheckInAt,
    CheckInInteractionType lastType = CheckInInteractionType.call,
    RelationshipStatus? status,
  }) => (
    relationship: RelationshipEntry(
      meta: Metadata(
        id: id,
        createdAt: testDate,
        updatedAt: testDate,
        dateFrom: testDate,
        dateTo: testDate,
      ),
      data: RelationshipData(
        title: title,
        important: important,
        checkInCadenceDays: cadenceDays,
        status:
            status ??
            RelationshipStatus.active(
              id: 'status-$id',
              createdAt: testDate,
              utcOffset: 0,
            ),
      ),
    ),
    lastCheckIn: lastCheckInAt == null
        ? null
        : CheckInEntry(
            meta: Metadata(
              id: 'check-$id',
              createdAt: lastCheckInAt,
              updatedAt: lastCheckInAt,
              dateFrom: lastCheckInAt,
              dateTo: lastCheckInAt,
            ),
            data: CheckInData(relationshipId: id, interactionType: lastType),
          ),
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    mockRepository = MockRelationshipRepository();
    mockNotifications = MockUpdateNotifications();
    getIt.registerSingleton<UpdateNotifications>(mockNotifications);
    // CategoryField (rendered by the add-person form) reads the category
    // name through `getIt<EntitiesCacheService>()`; default to "no category".
    final cacheService = MockEntitiesCacheService();
    when(() => cacheService.getCategoryById(any())).thenReturn(null);
    getIt.registerSingleton<EntitiesCacheService>(cacheService);
  });

  tearDown(() async {
    await getIt.unregister<UpdateNotifications>();
    await getIt.unregister<EntitiesCacheService>();
  });

  Widget buildPage({List<Override> overrides = const []}) =>
      makeTestableWidgetNoScroll(
        const RelationshipsPage(),
        overrides: [
          relationshipRepositoryProvider.overrideWithValue(mockRepository),
          personTimelineOverride(),
          // The person page's record button watches the app-wide recorder.
          audioRecorderControllerProvider.overrideWith(
            FakeAudioRecorderController.new,
          ),
          ...overrides,
        ],
      );

  testWidgets('the empty state says what the tab is for, and adds no second '
      "add button — adding is the page's bottom action", (tester) async {
    when(
      () => mockRepository.getRelationshipsByRecency(),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(
      find.text('Add the people you want to stay close to.'),
      findsOneWidget,
    );
    // A first-time reader otherwise meets a title and nothing else.
    expect(
      find.text(
        'Jot a line after you talk. Lotti shows who you have not spoken to '
        'in a while and, if you like, reminds you.',
      ),
      findsOneWidget,
    );
    // On a phone the launcher docks the page's one add action; neither the
    // header nor the empty state adds a second.
    expect(find.byIcon(LottiIcons.add), findsNothing);
  });

  testWidgets('a failed first load says the list did not load and offers '
      'Try again — never the empty tab', (tester) async {
    when(
      () => mockRepository.getRelationshipsByRecency(),
    ).thenThrow(Exception('db gone'));

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('people-load-failed')), findsOneWidget);
    expect(find.text("Your people didn't load."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(
      find.text('Add the people you want to stay close to.'),
      findsNothing,
    );
    // No search over a list that is not there.
    expect(find.byKey(const ValueKey('people-search')), findsNothing);
  });

  testWidgets('Try again reads the list again, and the rows replace the '
      'failure', (tester) async {
    // Every read fails — Riverpod's own retries included — until the
    // database is back; only then does Try again have something to find.
    var databaseBack = false;
    when(() => mockRepository.getRelationshipsByRecency()).thenAnswer((
      _,
    ) async {
      if (!databaseBack) throw Exception('db gone');
      return [item('rel-1', title: 'Anna')];
    });

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('people-load-failed')), findsOneWidget);

    databaseBack = true;
    await tester.tap(find.byKey(const ValueKey('people-load-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('people-load-failed')), findsNothing);
    expect(_rowNamed('Anna'), findsOneWidget);
  });

  testWidgets('the list turns over at midnight: due today becomes a day '
      'overdue with no write announcing it', (tester) async {
    // Weekly, last spoken a week ago this morning: due today.
    final morning = DateTime(2026, 8, 13, 10);
    var today = morning;
    when(() => mockRepository.getRelationshipsByRecency()).thenAnswer(
      (_) async => [
        item(
          'rel-1',
          title: 'Anna',
          important: true,
          cadenceDays: 7,
          lastCheckInAt: DateTime(2026, 8, 6, 9),
        ),
      ],
    );

    await withClock(Clock(() => today), () async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();
      expect(find.text('Due today'), findsOneWidget);

      // Midnight passes: only the day provider re-emits.
      today = morning.add(const Duration(days: 1));
      ProviderScope.containerOf(
        tester.element(find.byType(RelationshipsPage)),
      ).invalidate(taskDueDayProvider);
      await tester.pump();
    });

    expect(find.text('Due today'), findsNothing);
    expect(find.text('1 day overdue'), findsOneWidget);
  });

  testWidgets('searching keeps the matching people, a miss offers Clear '
      'search, and either clear brings everyone back', (tester) async {
    when(() => mockRepository.getRelationshipsByRecency()).thenAnswer(
      (_) async => [
        item('rel-1', title: 'Anna'),
        item('rel-2', title: 'Ben'),
      ],
    );
    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    final field = find.descendant(
      of: find.byKey(const ValueKey('people-search')),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'ann');
    await tester.pumpAndSettle();
    expect(_rowNamed('Anna'), findsOneWidget);
    expect(_rowNamed('Ben'), findsNothing);

    await tester.enterText(field, 'walrus');
    await tester.pumpAndSettle();
    expect(find.text('Nobody matches “walrus”'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('people-search-clear')));
    await tester.pumpAndSettle();
    expect(_rowNamed('Anna'), findsOneWidget);
    expect(_rowNamed('Ben'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);

    // The field's own clear button does the same.
    await tester.enterText(field, 'ben');
    await tester.pumpAndSettle();
    expect(_rowNamed('Anna'), findsNothing);
    await tester.tap(find.byIcon(LottiIcons.closeCircled));
    await tester.pumpAndSettle();
    expect(_rowNamed('Anna'), findsOneWidget);
  });

  testWidgets(
    'shows progress on the first load, then swaps it for the list',
    (tester) async {
      final firstLoad = Completer<List<RelationshipListItem>>();
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) => firstLoad.future);

      await tester.pumpWidget(buildPage());
      await tester.pump();

      // Nothing has resolved yet: the tab must not read as empty.
      expect(find.byType(DesignSystemSpinner), findsOneWidget);
      expect(
        find.text('Add the people you want to stay close to.'),
        findsNothing,
      );

      firstLoad.complete([item('rel-1', title: 'Anna')]);
      await tester.pumpAndSettle();

      expect(find.byType(DesignSystemSpinner), findsNothing);
      expect(_rowNamed('Anna'), findsOneWidget);
    },
  );

  testWidgets('tapping a row beams to that person', (tester) async {
    when(() => mockRepository.getRelationshipsByRecency()).thenAnswer(
      (_) async => [item('rel-1', title: 'Anna')],
    );
    final beamedTo = <String>[];
    beamToNamedOverride = beamedTo.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.tap(_rowNamed('Anna'));
    await tester.pumpAndSettle();

    expect(beamedTo, ['/people/rel-1']);
  });

  testWidgets('on a phone the list floats no add button and the header holds '
      'none — the launcher docks it (peopleTabDockAction)', (tester) async {
    when(
      () => mockRepository.getRelationshipsByRecency(),
    ).thenAnswer((_) async => [item('rel-1', title: 'Anna')]);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(_rowNamed('Anna'), findsOneWidget);
    expect(find.byKey(const ValueKey('people-add-person-fab')), findsNothing);
    expect(find.byIcon(LottiIcons.add), findsNothing);
  });

  testWidgets('peopleTabDockAction is a worded Add person action that opens '
      'the editor page', (tester) async {
    final beamedTo = <String>[];
    beamToNamedOverride = beamedTo.add;
    addTearDown(() => beamToNamedOverride = null);
    MobileNavDockAction? action;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Consumer(
          builder: (context, ref, _) {
            action = peopleTabDockAction(context);
            return const SizedBox.shrink();
          },
        ),
        overrides: [
          relationshipRepositoryProvider.overrideWithValue(mockRepository),
          personTimelineOverride(),
          // The person page's record button watches the app-wide recorder.
          audioRecorderControllerProvider.overrideWith(
            FakeAudioRecorderController.new,
          ),
        ],
      ),
    );
    await tester.pump();

    final messages = tester.element(find.byType(Consumer)).messages;
    // Worded, like the task list's: the plus alone would not say that this
    // one adds a person.
    expect(action!.worded, isTrue);
    expect(action!.icon, LottiIcons.add);
    expect(action!.label, messages.relationshipCreateTitle);

    action!.onPressed();
    await tester.pumpAndSettle();

    // A page, as a new goal's editor is — what saving or leaving it does is
    // the editor page's to test.
    expect(beamedTo, ['/people/new']);
  });

  testWidgets('a long press on a person opens Speak about them, already '
      'recording, without leaving the list', (tester) async {
    when(() => mockRepository.getRelationshipsByRecency()).thenAnswer(
      (_) async => [item('rel-1', title: 'Anna', important: true)],
    );
    when(
      () => mockRepository.getRelationshipById(any()),
    ).thenAnswer((_) async => item('rel-1', title: 'Anna').relationship);
    when(
      () => mockRepository.getCheckInsForRelationship(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => mockRepository.getEntriesForCheckIns(any()),
    ).thenAnswer((_) async => const {});
    when(
      () => mockRepository.getLinkedTasks(any()),
    ).thenAnswer((_) async => []);

    await withClock(Clock.fixed(testDate), () async {
      await tester.pumpWidget(
        buildPage(
          overrides: [
            pendingInteractionStoreProvider.overrideWithValue(
              FakePendingInteractionStore(),
            ),
            checkInTranscriptionServiceProvider.overrideWithValue(
              StubCheckInTranscriptionService(),
            ),
            personCaptureSorterProvider.overrideWithValue(
              PersonCaptureSorter(
                modelFor: (_) async => null,
                generate:
                    ({
                      required prompt,
                      required systemMessage,
                      required model,
                      required categoryId,
                    }) async => const [],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
    });

    await tester.longPress(_rowNamed('Anna'));
    // The live recorder animates: frames, not a settle.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final flow = tester.widget<PersonCaptureFlowView>(
      find.byType(PersonCaptureFlowView),
    );
    expect(flow.person.meta.id, 'rel-1');
    expect(
      find.byKey(const ValueKey('check-in-inline-recorder')),
      findsOneWidget,
    );
  });

  testWidgets(
    'renders one row per relationship, with persona avatars and inline stars '
    'only for important people',
    (tester) async {
      when(() => mockRepository.getRelationshipsByRecency()).thenAnswer(
        (_) async => [
          item(
            'rel-1',
            title: 'Anna',
            important: true,
            lastCheckInAt: DateTime(2026, 8, 12, 18),
          ),
          item('rel-2', title: 'Ben'),
        ],
      );

      await withClock(Clock.fixed(testDate), () async {
        await tester.pumpWidget(buildPage());
        await tester.pumpAndSettle();
      });

      expect(_rowNamed('Anna'), findsOneWidget);
      expect(_rowNamed('Ben'), findsOneWidget);
      // Persona avatars replace the bare person icon.
      expect(find.byType(PersonaAvatar), findsNWidgets(2));
      // No marker beside a name: the band says whether reminders are on
      // (the star went first — it read as a toggle it was not).
      expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
      expect(find.byIcon(LottiIconsFilled.star), findsNothing);
      // The status line is the last contact — what, when, cadence, with
      // the mono voice on the date alone — never "Tracking since …".
      // Anna is enrolled without a stored cadence: the line names the
      // runtime's monthly default, never "No cadence".
      expect(
        find.text('Call · Yesterday 18:00 · Monthly', findRichText: true),
        findsOneWidget,
      );
      // Ben has no check-in, no reminders and no interval: "Just added"
      // and nothing more — his band already says "No reminders".
      expect(find.text('Just added'), findsOneWidget);
      expect(find.textContaining('No cadence'), findsNothing);
      expect(
        find.text('Add the people you want to stay close to.'),
        findsNothing,
      );
    },
  );

  testWidgets('first load shows a spinner, not a blank page', (tester) async {
    final gate = Completer<List<RelationshipListItem>>();
    when(
      () => mockRepository.getRelationshipsByRecency(),
    ).thenAnswer((_) => gate.future);

    await tester.pumpWidget(buildPage());
    await tester.pump();

    expect(find.byType(DesignSystemSpinner), findsOneWidget);

    gate.complete([item('rel-1', title: 'Anna')]);
    await tester.pumpAndSettle();
    expect(find.byType(DesignSystemSpinner), findsNothing);
    expect(_rowNamed('Anna'), findsOneWidget);
  });

  testWidgets(
    'a notification-triggered reload keeps the previous rows on screen — '
    'the no-flash house rule, pinned',
    (tester) async {
      final updates = StreamController<Set<String>>.broadcast();
      addTearDown(updates.close);
      when(
        () => mockNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);
      var calls = 0;
      final second = Completer<List<RelationshipListItem>>();
      when(() => mockRepository.getRelationshipsByRecency()).thenAnswer((_) {
        calls++;
        if (calls == 1) {
          return Future.value([item('rel-1', title: 'Anna')]);
        }
        return second.future;
      });

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();
      expect(_rowNamed('Anna'), findsOneWidget);

      updates.add({relationshipNotification});
      await tester.pump();
      await tester.pump();

      // Mid-refetch: the established list must stay, with no loading shell.
      expect(calls, 2);
      expect(_rowNamed('Anna'), findsOneWidget);
      expect(find.byType(DesignSystemSpinner), findsNothing);

      second.complete([
        item('rel-1', title: 'Anna'),
        item('rel-2', title: 'Ben'),
      ]);
      await tester.pumpAndSettle();
      expect(_rowNamed('Ben'), findsOneWidget);
    },
  );

  // The import screen docks its Import action in a `bottomNavigationBar`, and
  // the mobile shell paints the nav pill over each tab's page stack — so a
  // push onto the tab's own navigator leaves that action behind the pill.
  // `bottomNavSafeNavigatorOf` is what lifts it above the shell.
  // Two doors, one destination: the header's glyph — whose only name is a
  // tooltip a phone never shows — and, on an empty tab, the same action in
  // words.
  for (final (door, finder) in [
    ('the header glyph', find.byType(DesignSystemIconAction)),
    (
      "the empty state's worded button",
      find.widgetWithText(DesignSystemButton, 'Import from contacts'),
    ),
  ]) {
    testWidgets('$door opens contact import above the shell, not inside the '
        'tab', (tester) async {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => []);

      final rootObserver = _RecordingNavigatorObserver();
      final nestedObserver = _RecordingNavigatorObserver();

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Navigator(
            observers: [nestedObserver],
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => const RelationshipsPage(),
            ),
          ),
          overrides: [
            relationshipRepositoryProvider.overrideWithValue(mockRepository),
            personTimelineOverride(),
            // The person page's record button watches the app-wide recorder.
            audioRecorderControllerProvider.overrideWith(
              FakeAudioRecorderController.new,
            ),
            contactsServiceProvider.overrideWithValue(
              _SupportedContactsService(),
            ),
          ],
          navigatorObservers: [rootObserver],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(finder);
      await tester.pump();

      expect(rootObserver.pushes, 1, reason: 'pushed above the shell');
      expect(nestedObserver.pushes, 0, reason: 'never onto the tab navigator');
    });
  }

  testWidgets('hides the import door on unsupported platforms (desktop)', (
    tester,
  ) async {
    when(
      () => mockRepository.getRelationshipsByRecency(),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(
      buildPage(
        overrides: [
          contactsServiceProvider.overrideWithValue(
            _UnsupportedContactsService(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(LottiIcons.contactImport), findsNothing);
    expect(find.text('Import from contacts'), findsNothing);
    expect(
      find.text('Add the people you want to stay close to.'),
      findsOneWidget,
    );
  });

  /// Five people across the three bands, seen on Thursday 13 Aug 10:30:
  /// Anna lapsed (weekly, last contact 3 Aug → due Mon 10 Aug, 3 days overdue),
  /// Ben due within the week (weekly, contacted this morning → Thu 20 Aug),
  /// Cara on track (monthly, 1 Aug → 31 Aug), Dan not important, Eve
  /// important but dormant.
  List<RelationshipListItem> crew() => [
    item(
      'rel-dan',
      title: 'Dan',
      lastCheckInAt: DateTime(2026, 8, 12, 18),
      lastType: CheckInInteractionType.inPerson,
    ),
    item(
      'rel-cara',
      title: 'Cara',
      important: true,
      cadenceDays: 30,
      lastCheckInAt: DateTime(2026, 8, 1, 9),
    ),
    item(
      'rel-ben',
      title: 'Ben',
      important: true,
      cadenceDays: 7,
      lastCheckInAt: DateTime(2026, 8, 13, 9),
    ),
    item(
      'rel-anna',
      title: 'Anna',
      important: true,
      cadenceDays: 7,
      lastCheckInAt: DateTime(2026, 8, 3, 9),
    ),
    item(
      'rel-eve',
      title: 'Eve',
      important: true,
      cadenceDays: 7,
      status: RelationshipStatus.dormant(
        id: 'status-eve',
        createdAt: testDate,
        utcOffset: 0,
      ),
    ),
  ];

  testWidgets('bands the list Due · On track · Not enrolled with counts, '
      'lapsed first, and every pill tells the truth', (tester) async {
    when(
      () => mockRepository.getRelationshipsByRecency(),
    ).thenAnswer((_) async => crew());

    await withClock(Clock.fixed(testDate), () async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();
    });

    expect(find.text('Due · 1'), findsOneWidget);
    expect(find.text('On track · 2'), findsOneWidget);
    // The last band sits under the fold on the test viewport now that the
    // summary card carries its "without reminders" line beneath both
    // halves; the list is lazy, so bring it on screen first.
    await tester.scrollUntilVisible(
      find.text('No reminders · 2'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No reminders · 2'), findsOneWidget);

    // Never "Due Mon" for a lapse that happened last Monday (P5).
    expect(find.text('3 days overdue'), findsOneWidget);
    expect(find.text('Due Mon'), findsNothing);
    expect(find.text('Due Thu'), findsOneWidget);
    // `Dormant` says something the *Not enrolled* heading above it does
    // not, so it stays.
    expect(find.text('Dormant'), findsOneWidget);

    // A pill that only repeats its own band heading is dropped: it spent
    // the row's trailing slot, and the width the name needs, to say the
    // word three rows up already said. `Due Thu` and `3 days overdue` carry a
    // time no heading can, so those survive — which is the whole rule.
    expect(
      find.text('On track · 2'),
      findsOneWidget,
      reason: 'the band heading carries the state',
    );
    expect(
      find.text('On track'),
      findsNothing,
      reason: 'no row under that heading repeats it as a pill',
    );
    expect(
      find.text('No reminders'),
      findsNothing,
      reason: 'the heading reads `Not enrolled · 2`; no row repeats it',
    );

    // Every row on screen at once, so their order can be read off: the
    // list is lazy and builds only what is visible.
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    double y(String name) => tester.getCenter(_rowNamed(name)).dy;
    expect(y('Anna'), lessThan(y('Ben')));
    expect(y('Ben'), lessThan(y('Cara')));
    expect(y('Cara'), lessThan(y('Dan')));
    expect(y('Cara'), lessThan(y('Eve')));
  });

  testWidgets('the summary card counts the bands and names who lapses next', (
    tester,
  ) async {
    when(
      () => mockRepository.getRelationshipsByRecency(),
    ).thenAnswer((_) async => crew());

    await withClock(Clock.fixed(testDate), () async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();
    });

    expect(find.byType(PeopleSummaryCard), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('/ 3 with reminders'), findsOneWidget);
    // Caption, name, day — the day on its own line so it is never
    // the part that ellipses.
    expect(find.text('Next due'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PeopleSummaryCard),
        matching: find.text('Ben'),
      ),
      findsOneWidget,
    );
    expect(find.text('Thu 20 Aug'), findsOneWidget);
    expect(find.text('2 people without reminders'), findsOneWidget);
  });

  testWidgets('the summary card opens the person each half is about', (
    tester,
  ) async {
    when(
      () => mockRepository.getRelationshipsByRecency(),
    ).thenAnswer((_) async => crew());
    final beamedTo = <String>[];
    beamToNamedOverride = beamedTo.add;
    addTearDown(() => beamToNamedOverride = null);

    await withClock(Clock.fixed(testDate), () async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();
    });

    // The count is about the longest lapse; the sentence is about the next
    // one. The card used to name a person and then leave the reader to go
    // and find them in the list below.
    await tester.tap(find.byKey(const ValueKey('people-summary-due-open')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('people-summary-next-due-open')),
    );
    await tester.pumpAndSettle();

    expect(beamedTo, ['/people/rel-anna', '/people/rel-ben']);
  });

  testWidgets('a person who is not important reads Not enrolled, with no '
      'cadence claim', (tester) async {
    when(() => mockRepository.getRelationshipsByRecency()).thenAnswer(
      (_) async => [item('rel-1', title: 'Anna')],
    );

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(_rowNamed('Anna'), findsOneWidget);
    // The band heading carries the state; the row does not repeat it.
    expect(find.text('No reminders · 1'), findsOneWidget);
    expect(find.text('No reminders'), findsNothing);
    expect(find.byKey(const ValueKey('people-row-state')), findsNothing);
    expect(find.text('On track'), findsNothing);
    expect(find.byType(PeopleSummaryCard), findsOneWidget);
  });

  group('desktop split', () {
    late MockNavService navService;
    late ValueNotifier<String?> selected;
    late ValueNotifier<bool> chatOpen;
    late ValueNotifier<String?> checkInOpen;

    setUp(() {
      navService = MockNavService();
      selected = ValueNotifier<String?>(null);
      chatOpen = ValueNotifier<bool>(false);
      checkInOpen = ValueNotifier<String?>(null);
      when(
        () => navService.desktopRelationshipCheckInId,
      ).thenReturn(checkInOpen);
      when(() => navService.isDesktopMode).thenReturn(true);
      when(
        () => navService.desktopSelectedRelationshipId,
      ).thenReturn(selected);
      when(
        () => navService.desktopRelationshipChatOpen,
      ).thenReturn(chatOpen);
      // The person page's action bar asks which page is on screen for its
      // recording row.
      final active = ValueNotifier<String>('/people');
      addTearDown(active.dispose);
      when(() => navService.activeRoute).thenAnswer((_) => active.value);
      when(() => navService.activeRouteChanges).thenReturn(active);
      final settingsDb = MockSettingsDb();
      when(
        () => settingsDb.itemsByKeys(any()),
      ).thenAnswer((_) async => <String, String?>{});
      when(() => settingsDb.itemByKey(any())).thenAnswer((_) async => null);
      when(
        () => settingsDb.saveSettingsItem(any(), any()),
      ).thenAnswer((_) async => 1);
      getIt
        ..registerSingleton<NavService>(navService)
        ..registerSingleton<SettingsDb>(settingsDb);
    });

    tearDown(() async {
      selected.dispose();
      chatOpen.dispose();
      checkInOpen.dispose();
      await getIt.unregister<NavService>();
      await getIt.unregister<SettingsDb>();
    });

    /// [paneWidth] is the width the People page gets inside the window —
    /// narrower than the window where the app's own sidebar takes a share.
    Future<void> pumpDesktop(
      WidgetTester tester, {
      double width = 1280,
      double? paneWidth,
    }) async {
      tester.view
        ..physicalSize = Size(width, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await withClock(Clock.fixed(testDate), () async {
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: paneWidth ?? width,
                child: const RelationshipsPage(),
              ),
            ),
            mediaQueryData: MediaQueryData(size: Size(width, 800)),
            overrides: [
              relationshipRepositoryProvider.overrideWithValue(mockRepository),
              personTimelineOverride(),
              // The person page's record button watches the app-wide recorder.
              audioRecorderControllerProvider.overrideWith(
                FakeAudioRecorderController.new,
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
      });
    }

    testWidgets('with no selection the list pane sits beside the empty state, '
        'and adding a person is the labelled floating button', (tester) async {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => crew());

      await pumpDesktop(tester);

      expect(_rowNamed('Anna'), findsOneWidget);
      final context = tester.element(find.byType(RelationshipsPage));
      expect(
        find.text(context.messages.relationshipsSelectPersonHint),
        findsOneWidget,
      );
      final fab = find.byKey(const ValueKey('people-add-person-fab'));
      expect(fab, findsOneWidget);
      // Worded like the task list's, so the plus says what it adds.
      expect(
        find.descendant(
          of: fab,
          matching: find.text(context.messages.relationshipCreateTitle),
        ),
        findsOneWidget,
      );
      // It floats in the list pane's bottom corner, not in the header.
      final listPane = tester.getRect(find.byType(CustomScrollView));
      final fabRect = tester.getRect(fab);
      expect(fabRect.right, lessThanOrEqualTo(listPane.right));
      expect(fabRect.center.dy, greaterThan(listPane.center.dy));
      expect(find.byIcon(LottiIcons.add), findsOneWidget);
      expect(find.byType(RelationshipDetailsPage), findsNothing);
    });

    testWidgets('the floating Add person button opens the editor page', (
      tester,
    ) async {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => crew());
      final beamedTo = <String>[];
      beamToNamedOverride = beamedTo.add;
      addTearDown(() => beamToNamedOverride = null);

      await pumpDesktop(tester);
      await tester.tap(find.byKey(const ValueKey('people-add-person-fab')));
      await tester.pumpAndSettle();

      expect(beamedTo, ['/people/new']);
    });

    testWidgets('an empty list keeps the floating button as its one add '
        'action', (tester) async {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => []);

      await pumpDesktop(tester);

      expect(
        find.byKey(const ValueKey('people-add-person-fab')),
        findsOneWidget,
      );
      expect(find.byIcon(LottiIcons.add), findsOneWidget);
    });

    testWidgets('dragging the divider widens the list pane', (tester) async {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => crew());

      await pumpDesktop(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(RelationshipsPage)),
      );
      expect(
        container.read(paneWidthControllerProvider).listPaneWidth,
        defaultListPaneWidth,
      );

      await tester.drag(find.byType(ResizableDivider), const Offset(40, 0));
      await tester.pump();

      expect(
        container.read(paneWidthControllerProvider).listPaneWidth,
        defaultListPaneWidth + 40,
      );
      // Let the persist debounce fire so no timer leaks past the test.
      await tester.pump(persistDebounce);
    });

    testWidgets('with a person selected the list can fold away and come '
        'back through the show-list-pane button', (tester) async {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => crew());
      final anna = crew().firstWhere((i) => i.relationship.id == 'rel-anna');
      when(
        () => mockRepository.getRelationshipById('rel-anna'),
      ).thenAnswer((_) async => anna.relationship);
      when(
        () => mockRepository.getCheckInsForRelationship('rel-anna'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.getLinkedTasks('rel-anna'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.getEntriesForCheckIns(any()),
      ).thenAnswer((_) async => const {});
      selected.value = 'rel-anna';

      await pumpDesktop(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(RelationshipsPage)),
      );
      // The split's controller is exposed to its descendants; the detail
      // page is one.
      ListDetailFocusTraversal.maybeOf(
        tester.element(find.byType(RelationshipDetailsPage)),
      )!.hideListPane();
      await tester.pumpAndSettle();
      expect(
        container.read(paneWidthControllerProvider).listPaneCollapsed,
        isTrue,
      );
      expect(find.byType(ResizableDivider), findsNothing);
      expect(
        find.byKey(const ValueKey('people-show-list-pane')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('people-show-list-pane')));
      await tester.pumpAndSettle();
      expect(
        container.read(paneWidthControllerProvider).listPaneCollapsed,
        isFalse,
      );
      expect(find.byType(ResizableDivider), findsOneWidget);
      // Let the persist debounce fire so no timer leaks past the test.
      await tester.pump(persistDebounce);
    });

    testWidgets('the selected person fills the detail pane and wears the '
        'selected wash on the list', (tester) async {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => crew());
      final anna = crew().firstWhere((i) => i.relationship.id == 'rel-anna');
      when(
        () => mockRepository.getRelationshipById('rel-anna'),
      ).thenAnswer((_) async => anna.relationship);
      when(
        () => mockRepository.getCheckInsForRelationship('rel-anna'),
      ).thenAnswer((_) async => [anna.lastCheckIn!]);
      when(
        () => mockRepository.getLinkedTasks('rel-anna'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.getEntriesForCheckIns(any()),
      ).thenAnswer((_) async => const {});
      selected.value = 'rel-anna';

      await pumpDesktop(tester);

      expect(find.byType(RelationshipDetailsPage), findsOneWidget);
      // The page's own app bar names the person, so the name appears
      // twice: once on the list row, once on the page beside it.
      expect(_rowNamed('Anna'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(RelationshipDetailsPage),
          matching: find.textContaining('Anna', findRichText: true),
        ),
        findsWidgets,
      );
      PeopleListRow rowIn(String key) => tester.widget<PeopleListRow>(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(PeopleListRow),
        ),
      );
      final selectedRow = rowIn('people-row-rel-anna');
      final otherRow = rowIn('people-row-rel-ben');
      expect(selectedRow.selected, isTrue);
      expect(otherRow.selected, isFalse);
    });

    testWidgets('a check-in takes over the detail pane beside the list, and '
        'back leads to the person', (tester) async {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => crew());
      final anna = crew().firstWhere((i) => i.relationship.id == 'rel-anna');
      final checkIn = anna.lastCheckIn!;
      when(
        () => mockRepository.getRelationshipById('rel-anna'),
      ).thenAnswer((_) async => anna.relationship);
      when(
        () => mockRepository.getCheckInsForRelationship('rel-anna'),
      ).thenAnswer((_) async => [checkIn]);
      when(
        () => mockRepository.getLinkedTasks('rel-anna'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.getEntriesForCheckIns(any()),
      ).thenAnswer((_) async => const {});
      selected.value = 'rel-anna';
      checkInOpen.value = checkIn.meta.id;

      await pumpDesktop(tester);

      expect(find.byType(CheckInDetailView), findsOneWidget);
      expect(find.byType(RelationshipDetailsPage), findsNothing);
      expect(find.byKey(const ValueKey('people-row-rel-ben')), findsOneWidget);

      final navigated = <String>[];
      beamToNamedOverride = navigated.add;
      addTearDown(() => beamToNamedOverride = null);
      await tester.tap(find.byKey(const ValueKey('check-in-detail-back')));

      expect(navigated, ['/people/rel-anna']);
    });

    void stubAnna() {
      when(
        () => mockRepository.getRelationshipsByRecency(),
      ).thenAnswer((_) async => crew());
      final anna = crew().firstWhere((i) => i.relationship.id == 'rel-anna');
      when(
        () => mockRepository.getRelationshipById('rel-anna'),
      ).thenAnswer((_) async => anna.relationship);
      when(
        () => mockRepository.getCheckInsForRelationship('rel-anna'),
      ).thenAnswer((_) async => [anna.lastCheckIn!]);
      when(
        () => mockRepository.getLinkedTasks('rel-anna'),
      ).thenAnswer((_) async => []);
      when(
        () => mockRepository.getEntriesForCheckIns(any()),
      ).thenAnswer((_) async => const {});
      selected.value = 'rel-anna';
      chatOpen.value = true;
    }

    final rowBen = find.byKey(const ValueKey('people-row-rel-ben'));

    // The chat is the shared side sheet over the person's page: the page
    // and the list keep their room, and the URL never claims a chat the
    // screen is not showing.
    testWidgets('a /chat address opens the chat in the side sheet over the '
        'page, hands the address back to the person, and closing it keeps '
        'the page mounted', (tester) async {
      stubAnna();
      final navigated = <String>[];
      beamToNamedOverride = navigated.add;
      addTearDown(() => beamToNamedOverride = null);

      await pumpDesktop(tester, width: 1600);

      expect(navigated, ['/people/rel-anna']);
      final chat = find.byType(RelationshipChatPane);
      expect(chat, findsOneWidget);
      expect(
        tester.getSize(chat).width,
        moreOrLessEquals(kAgentChatSheetWidth, epsilon: 1),
      );
      // Over the page, not beside it: the page and the list keep their room.
      expect(find.byType(RelationshipDetailsPage), findsOneWidget);
      expect(rowBen, findsOneWidget);
      final pageState = tester.state(find.byType(RelationshipDetailsPage));

      expect(find.byKey(const ValueKey('person-chat-back')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('person-chat-close')));
      await tester.pumpAndSettle();
      expect(find.byType(RelationshipChatPane), findsNothing);
      expect(
        tester.state(find.byType(RelationshipDetailsPage)),
        same(pageState),
        reason: 'closing the chat never rebuilds the page',
      );
    });

    testWidgets('the list never steps aside for the chat, even where the '
        'pane is narrow', (tester) async {
      stubAnna();
      beamToNamedOverride = (_) {};
      addTearDown(() => beamToNamedOverride = null);

      await pumpDesktop(tester);

      expect(find.byType(RelationshipChatPane), findsOneWidget);
      expect(rowBen, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

class _UnsupportedContactsService implements ContactsService {
  @override
  bool get isSupported => false;

  @override
  Future<ContactsAccess> requestReadAccess() async => ContactsAccess.denied;

  @override
  Future<ImportedContact?> pickSingle() async => null;

  @override
  Future<List<ImportedContact>> readAll() async => const [];

  @override
  Future<ImportedContact?> readById(String id) async => null;

  @override
  Future<void> openSystemSettings() async {}
}

/// The row for [name]. The name is a `Text.rich` (the enrolment sparkle
/// rides inside it as a `WidgetSpan`, so `toPlainText` carries a placeholder
/// character), and the summary card names the next-due person as well —
/// so the lookup is scoped to the rows and matches on a substring.
Finder _rowNamed(String name) => find.descendant(
  of: find.byType(PeopleListRow),
  matching: find.textContaining(name, findRichText: true),
);
