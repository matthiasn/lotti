import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/sync/state/conflict_page_controller.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflicts_page.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_list_item.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/widgets/app_bar/settings_header_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';
import '../../widgets/conflicts/conflict_test_entities.dart';

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

late MockUpdateNotifications _notifications;
late StreamController<Set<String>> _changedIds;

/// Registers [db] and the services the page reads beside it.
void _registerServices(MockJournalDb db) {
  _notifications = MockUpdateNotifications();
  _changedIds = StreamController<Set<String>>.broadcast();
  addTearDown(_changedIds.close);
  when(
    () => _notifications.updateStream,
  ).thenAnswer((_) => _changedIds.stream);
  final clocks = MockVectorClockService();
  when(clocks.getHost).thenAnswer((_) async => 'own');
  final settings = MockSettingsDb();
  when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
  when(
    () => db.journalEntityMapForIdsIncludingDeleted(any()),
  ).thenAnswer((_) async => {});
  when(
    () => db.watchConfigFlag(any()),
  ).thenAnswer((_) => Stream.value(false));
  getIt
    ..registerSingleton<UserActivityService>(UserActivityService())
    ..registerSingleton<UpdateNotifications>(_notifications)
    ..registerSingleton<VectorClockService>(clocks)
    ..registerSingleton<SettingsDb>(settings)
    ..registerSingleton<JournalDb>(db);
}

/// The name of [unresolvedConflict]'s entry: the first line of its text.
final String _entryName = testTextEntry.entryText!.plainText.split('\n').first;

/// Pumps a [ConflictsPage] with the given mock DB already registered in GetIt.
Future<void> _pumpConflictsPage(WidgetTester tester) async {
  await tester.pumpWidget(
    makeTestableWidget(
      const SizedBox(
        width: 600,
        height: 900,
        child: ConflictsPage(),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ConflictsPage – stream states & navigation', () {
    late MockJournalDb mockDb;

    setUp(() {
      mockDb = MockJournalDb();
      _registerServices(mockDb);
    });

    tearDown(getIt.reset);

    // -----------------------------------------------------------------------
    // ConflictsBody delegates to ConflictsPage (line 23)
    // -----------------------------------------------------------------------
    testWidgets(
      'ConflictsBody renders the same content as ConflictsPage',
      (tester) async {
        when(
          () => mockDb.watchConflicts(ConflictStatus.unresolved),
        ).thenAnswer(
          (_) => Stream<List<Conflict>>.fromIterable([
            [unresolvedConflict],
          ]),
        );
        when(
          () => mockDb.watchConflicts(ConflictStatus.resolved),
        ).thenAnswer(
          (_) => Stream<List<Conflict>>.fromIterable([
            <Conflict>[],
          ]),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            const SizedBox(
              width: 600,
              height: 900,
              child: ConflictsBody(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The detail pane's breadcrumb names the page, so the body drops
        // the title bar and keeps the filter row with its counts.
        expect(find.byType(SettingsHeaderBar), findsNothing);
        expect(find.text('Sync Conflicts'), findsNothing);
        expect(find.text('Unresolved · 1 item'), findsOneWidget);
      },
    );

    // -----------------------------------------------------------------------
    // Error in unresolved subscription (lines 67–69)
    // -----------------------------------------------------------------------
    testWidgets(
      'unresolved subscription error is forwarded without crashing the page',
      (tester) async {
        final unresolvedController = StreamController<List<Conflict>>();
        final resolvedController = StreamController<List<Conflict>>();

        when(
          () => mockDb.watchConflicts(ConflictStatus.unresolved),
        ).thenAnswer((_) => unresolvedController.stream);
        when(
          () => mockDb.watchConflicts(ConflictStatus.resolved),
        ).thenAnswer((_) => resolvedController.stream);

        await _pumpConflictsPage(tester);
        await tester.pump();

        // Before any data: loading spinner is shown.
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Emit an error on the unresolved subscription (exercises lines 67–69).
        unresolvedController.addError(StateError('db failure'));
        resolvedController.add(<Conflict>[]);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // When the combined controller forwards the error, the StreamBuilder
        // still has no data (hasData == false) so the spinner remains — the
        // key guarantee is that the widget tree did not crash.
        expect(find.byType(ConflictsPage), findsOneWidget);

        await unresolvedController.close();
        await resolvedController.close();
      },
    );

    // -----------------------------------------------------------------------
    // Error in resolved subscription (lines 81–83)
    // -----------------------------------------------------------------------
    testWidgets(
      'resolved subscription error is forwarded without crashing the page',
      (tester) async {
        final unresolvedController = StreamController<List<Conflict>>();
        final resolvedController = StreamController<List<Conflict>>();

        when(
          () => mockDb.watchConflicts(ConflictStatus.unresolved),
        ).thenAnswer((_) => unresolvedController.stream);
        when(
          () => mockDb.watchConflicts(ConflictStatus.resolved),
        ).thenAnswer((_) => resolvedController.stream);

        await _pumpConflictsPage(tester);
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Emit an error on the resolved subscription (exercises lines 81–83).
        resolvedController.addError(StateError('resolved db error'));
        unresolvedController.add(<Conflict>[]);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // Widget tree still alive after the error was forwarded.
        expect(find.byType(ConflictsPage), findsOneWidget);

        await unresolvedController.close();
        await resolvedController.close();
      },
    );

    // -----------------------------------------------------------------------
    // onCancel tears the combined stream down so a remount re-subscribes
    // -----------------------------------------------------------------------
    testWidgets(
      'removing the page cancels its subscriptions and a remount '
      're-subscribes cleanly',
      (tester) async {
        final unresolvedController =
            StreamController<List<Conflict>>.broadcast();
        final resolvedController = StreamController<List<Conflict>>.broadcast();

        when(
          () => mockDb.watchConflicts(ConflictStatus.unresolved),
        ).thenAnswer((_) => unresolvedController.stream);
        when(
          () => mockDb.watchConflicts(ConflictStatus.resolved),
        ).thenAnswer((_) => resolvedController.stream);

        await _pumpConflictsPage(tester);
        await tester.pump();

        unresolvedController.add([unresolvedConflict]);
        resolvedController.add(<Conflict>[]);

        await tester.pumpAndSettle();
        expect(find.text('Unresolved · 1 item'), findsOneWidget);

        // Remove the widget from the tree; this cancels the stream listener,
        // which triggers onCancel and tears down both inner subscriptions.
        await tester.pumpWidget(
          makeTestableWidget(const SizedBox.shrink()),
        );
        await tester.pumpAndSettle();

        // Pump the page back in to verify it can re-subscribe cleanly after
        // the previous subscription was torn down.
        when(
          () => mockDb.watchConflicts(ConflictStatus.unresolved),
        ).thenAnswer(
          (_) => Stream<List<Conflict>>.fromIterable([
            [unresolvedConflict],
          ]),
        );
        when(
          () => mockDb.watchConflicts(ConflictStatus.resolved),
        ).thenAnswer(
          (_) => Stream<List<Conflict>>.fromIterable([
            <Conflict>[],
          ]),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            const SizedBox(
              width: 600,
              height: 900,
              child: ConflictsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Unresolved · 1 item'), findsOneWidget);

        await unresolvedController.close();
        await resolvedController.close();
      },
    );

    // -----------------------------------------------------------------------
    // onTap navigates to conflict detail (line 157)
    // -----------------------------------------------------------------------
    testWidgets(
      'tapping a conflict list item navigates to the conflict detail route',
      (tester) async {
        when(
          () => mockDb.watchConflicts(ConflictStatus.unresolved),
        ).thenAnswer(
          (_) => Stream<List<Conflict>>.fromIterable([
            [unresolvedConflict],
          ]),
        );
        when(
          () => mockDb.watchConflicts(ConflictStatus.resolved),
        ).thenAnswer(
          (_) => Stream<List<Conflict>>.fromIterable([
            <Conflict>[],
          ]),
        );

        String? capturedPath;
        beamToNamedOverride = (path) => capturedPath = path;
        addTearDown(() => beamToNamedOverride = null);

        await _pumpConflictsPage(tester);
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ConflictsPage)),
        );
        container.read(lastSettledConflictProvider.notifier).settle((
          name: 'Settled before',
          isDeletion: false,
        ));

        final listItemFinder = find.text(_entryName);
        expect(listItemFinder, findsOneWidget);
        await tester.ensureVisible(listItemFinder);
        await tester.tap(listItemFinder);
        await tester.pumpAndSettle();

        expect(
          capturedPath,
          '/settings/advanced/conflicts/${unresolvedConflict.id}',
        );
        // Opened by hand, the page does not speak of the one before.
        expect(container.read(lastSettledConflictProvider), isNull);
      },
    );

    testWidgets('the list emptied by settling the last one says so', (
      tester,
    ) async {
      for (final status in [
        ConflictStatus.unresolved,
        ConflictStatus.resolved,
      ]) {
        when(
          () => mockDb.watchConflicts(status),
        ).thenAnswer((_) => Stream.value(const []));
      }
      await _pumpConflictsPage(tester);
      await tester.pumpAndSettle();
      expect(find.text('No conflicts left'), findsNothing);

      ProviderScope.containerOf(tester.element(find.byType(ConflictsPage)))
          .read(lastSettledConflictProvider.notifier)
          .settle((name: 'Ship', isDeletion: false));
      await tester.pumpAndSettle();
      expect(find.text('No conflicts left'), findsOneWidget);
      expect(find.textContaining('with the next sync'), findsOneWidget);
    });
  });

  group('entries, not versions', () {
    const own = VectorClock({'own': 2, 'b': 1, 'c': 1});
    final stored = entryOf(text: 'Recycler', starred: true, vectorClock: own);
    final fromB = entryOf(
      text: 'Recycler',
      vectorClock: const VectorClock({'own': 1, 'b': 2, 'c': 1}),
    );
    final fromC = entryOf(
      text: 'Recycler',
      starred: false,
      vectorClock: const VectorClock({'own': 1, 'b': 1, 'c': 2}),
    );
    late MockJournalDb db;
    late Map<String, JournalEntity> rows;

    setUp(() {
      db = MockJournalDb();
      _registerServices(db);
      rows = {'e1': stored};
      when(
        () => db.journalEntityMapForIdsIncludingDeleted(any()),
      ).thenAnswer((_) async => rows);
      when(
        () => db.watchConflicts(ConflictStatus.unresolved),
      ).thenAnswer(
        (_) => Stream.value([conflictOf(fromB), conflictOf(fromC)]),
      );
      when(
        () => db.watchConflicts(ConflictStatus.resolved),
      ).thenAnswer((_) => Stream.value([]));
    });

    tearDown(getIt.reset);

    testWidgets('three versions of one entry are one row, counted once', (
      tester,
    ) async {
      String? path;
      beamToNamedOverride = (to) => path = to;
      addTearDown(() => beamToNamedOverride = null);
      await _pumpConflictsPage(tester);
      await tester.pumpAndSettle();

      expect(find.byType(ConflictListItem), findsOneWidget);
      expect(find.text('Unresolved · 1 item'), findsOneWidget);
      expect(find.text('Starred: Yes'), findsOneWidget);
      expect(find.text('Starred: Not set'), findsOneWidget);
      expect(find.text('Starred: No'), findsOneWidget);
      // Resolved conflicts are looked up too: their entry may have become
      // private since.
      verify(
        () => db.journalEntityMapForIdsIncludingDeleted({'e1'}),
      ).called(1);

      // No version in the link: the page starts with the oldest open one.
      await tester.tap(find.text('Recycler'));
      expect(path, '/settings/advanced/conflicts/e1');
    });

    testWidgets('the closing line stands under the text of the cards', (
      tester,
    ) async {
      for (final width in [390.0, 900.0]) {
        tester.view
          ..physicalSize = Size(width, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          makeTestableWidget(
            SizedBox(width: width, height: 900, child: const ConflictsPage()),
            mediaQueryData: MediaQueryData(size: Size(width, 900)),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester
              .getTopLeft(find.text('Every version is kept until you decide.'))
              .dx,
          tester.getTopLeft(find.text('Recycler')).dx,
          reason: '$width',
        );
      }
    });

    testWidgets('an edit of a listed entry shows, one of another does not', (
      tester,
    ) async {
      await _pumpConflictsPage(tester);
      await tester.pumpAndSettle();

      rows = {
        'e1': entryOf(text: 'Renamed', starred: true, vectorClock: own),
      };
      _changedIds.add({'other'});
      await tester.pumpAndSettle();
      expect(find.text('Recycler'), findsOneWidget);

      _changedIds.add({'e1'});
      await tester.pumpAndSettle();
      expect(find.text('Renamed'), findsOneWidget);
    });

    testWidgets('a private entry shows its name only with the flag on', (
      tester,
    ) async {
      final flag = StreamController<bool>.broadcast();
      addTearDown(flag.close);
      when(() => db.watchConfigFlag(any())).thenAnswer((_) => flag.stream);
      rows = {'e1': entryOf(text: 'Recycler', private: true, vectorClock: own)};
      await _pumpConflictsPage(tester);
      // Before the flag is known, too, nothing of the entry shows.
      await tester.pumpAndSettle();
      expect(find.text('Private entry'), findsOneWidget);
      expect(find.text('Recycler'), findsNothing);

      flag.add(true);
      await tester.pumpAndSettle();
      expect(find.text('Recycler'), findsOneWidget);
      expect(find.text('Private entry'), findsNothing);
    });
  });

  group('ConflictsPage Widget Tests', () {
    final mockJournalDb = MockJournalDb();

    setUp(() {
      _registerServices(mockJournalDb);
      when(
        () => mockJournalDb.watchConflicts(ConflictStatus.resolved),
      ).thenAnswer(
        (_) => Stream<List<Conflict>>.fromIterable([
          [resolvedConflict],
        ]),
      );
      when(
        () => mockJournalDb.watchConflicts(ConflictStatus.unresolved),
      ).thenAnswer(
        (_) => Stream<List<Conflict>>.fromIterable([
          [unresolvedConflict],
        ]),
      );
    });

    tearDown(getIt.reset);

    testWidgets('Conflicts list page is displayed', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: 1000,
              maxWidth: 1000,
            ),
            child: const ConflictsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Sync Conflicts'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('syncFilter-unresolved')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('syncFilter-resolved')), findsOneWidget);

      expect(find.text('Unresolved · 1 item'), findsOneWidget);
      expect(find.text(_entryName), findsOneWidget);
      expect(
        find.text('Every version is kept until you decide.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('syncFilter-resolved')));
      await tester.pumpAndSettle();

      expect(find.text('Resolved · 1 item'), findsOneWidget);
      expect(find.text(_entryName), findsOneWidget);
      expect(
        find.text('Every version is kept until you decide.'),
        findsNothing,
      );
    });

    testWidgets('segmented filters stay pinned while scrolling', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          const SizedBox(
            width: 500,
            height: 1000,
            child: ConflictsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();

      final resolvedFilter = find.byKey(const ValueKey('syncFilter-resolved'));
      await tester.ensureVisible(resolvedFilter);
      await tester.tap(resolvedFilter);
      await tester.pumpAndSettle();

      expect(find.textContaining('Resolved · 1 item'), findsOneWidget);
    });

    testWidgets('shows empty state when streams emit no conflicts', (
      tester,
    ) async {
      when(
        () => mockJournalDb.watchConflicts(ConflictStatus.resolved),
      ).thenAnswer(
        (_) => Stream<List<Conflict>>.fromIterable([
          <Conflict>[],
        ]),
      );

      when(
        () => mockJournalDb.watchConflicts(ConflictStatus.unresolved),
      ).thenAnswer(
        (_) => Stream<List<Conflict>>.fromIterable([
          <Conflict>[],
        ]),
      );

      await tester.pumpWidget(
        makeTestableWidget(
          const SizedBox(
            width: 500,
            height: 1000,
            child: ConflictsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No conflicts detected'), findsOneWidget);
      expect(find.textContaining('0 items'), findsWidgets);
    });

    testWidgets('shows loader before the first conflict snapshot', (
      tester,
    ) async {
      final unresolvedController = StreamController<List<Conflict>>();
      final resolvedController = StreamController<List<Conflict>>();

      when(
        () => mockJournalDb.watchConflicts(ConflictStatus.unresolved),
      ).thenAnswer((_) => unresolvedController.stream);
      when(
        () => mockJournalDb.watchConflicts(ConflictStatus.resolved),
      ).thenAnswer((_) => resolvedController.stream);

      await tester.pumpWidget(
        makeTestableWidget(
          const SizedBox(
            width: 500,
            height: 1000,
            child: ConflictsPage(),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      unresolvedController.add(<Conflict>[]);
      resolvedController.add(<Conflict>[]);

      await tester.pumpAndSettle();

      expect(find.text('No conflicts detected'), findsOneWidget);

      await unresolvedController.close();
      await resolvedController.close();
    });
  });
}
