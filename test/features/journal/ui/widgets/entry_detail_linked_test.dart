import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/journal/state/linked_entries_activity_filter.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/entry_detail_linked.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details_widget.dart';
import 'package:lotti/features/journal/ui/widgets/linked_entries_activity_filter_bar.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/health_import.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/link_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../classes/social_post_fixtures.dart';
import '../../../../helpers/path_provider.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';

LinkedDbEntry _linkedDbEntry(EntryLink link) {
  return LinkedDbEntry(
    id: link.id,
    fromId: link.fromId,
    toId: link.toId,
    type: 'basic',
    serialized: jsonEncode(link),
    hidden: link.hidden,
    createdAt: link.createdAt,
    updatedAt: link.updatedAt,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var mockJournalDb = MockJournalDb();
  var mockPersistenceLogic = MockPersistenceLogic();
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockEntitiesCacheService = MockEntitiesCacheService();

  group('LinkedEntriesWidget Key Builder Tests - ', () {
    setUpAll(() {
      setFakeDocumentsPath();
      registerFallbackValue(FakeMeasurementData());
    });

    setUp(() async {
      mockJournalDb = mockJournalDbWithMeasurableTypes([
        measurableWater,
        measurableChocolate,
      ]);
      mockPersistenceLogic = MockPersistenceLogic();

      final mockTimeService = MockTimeService();
      final mockEditorStateService = MockEditorStateService();
      final mockHealthImport = MockHealthImport();

      getIt
        ..registerSingleton<Directory>(await getApplicationDocumentsDirectory())
        ..registerSingleton<UserActivityService>(UserActivityService())
        ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
        ..registerSingleton<EditorStateService>(mockEditorStateService)
        ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
        ..registerSingleton<LinkService>(MockLinkService())
        ..registerSingleton<HealthImport>(mockHealthImport)
        ..registerSingleton<TimeService>(mockTimeService)
        ..registerSingleton<JournalDb>(mockJournalDb)
        ..registerSingleton<PersistenceLogic>(mockPersistenceLogic);

      when(() => mockEntitiesCacheService.sortedCategories).thenAnswer(
        (_) => [categoryMindfulness],
      );

      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );

      when(() => mockJournalDb.watchConfigFlags()).thenAnswer(
        (_) => Stream<Set<ConfigFlag>>.fromIterable([
          <ConfigFlag>{
            const ConfigFlag(
              name: 'private',
              description: 'Show private entries?',
              status: true,
            ),
          },
        ]),
      );

      when(
        () => mockEditorStateService.getUnsavedStream(
          any(),
          any(),
        ),
      ).thenAnswer(
        (_) => Stream<bool>.fromIterable([false]),
      );

      when(
        mockTimeService.getStream,
      ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([]));
    });

    tearDown(getIt.reset);

    testWidgets('accepts custom key builder parameter', (tester) async {
      final customKeys = <String, GlobalKey>{};
      GlobalKey customKeyBuilder(String entryId) {
        return customKeys.putIfAbsent(
          entryId,
          () => GlobalKey(debugLabel: 'custom_$entryId'),
        );
      }

      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => testTask);

      when(
        () => mockJournalDb.getLinkedEntities(testTask.meta.id),
      ).thenAnswer(
        (_) async => [],
      );

      // Should compile and run without errors when custom key builder provided
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(
            testTask,
            entryKeyBuilder: customKeyBuilder,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Widget should render successfully
      expect(find.byType(LinkedEntriesWidget), findsOneWidget);
    });

    testWidgets('uses default key when builder not provided', (tester) async {
      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => testTask);

      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      when(
        () => mockJournalDb.getLinkedEntities(testTask.meta.id),
      ).thenAnswer(
        (_) async => [testTextEntry],
      );

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(testTask),
        ),
      );

      await tester.pumpAndSettle();

      // Widget should render successfully with default keys
      expect(find.byType(LinkedEntriesWidget), findsOneWidget);
    });

    testWidgets('widget compiles with nullable key builder', (tester) async {
      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => testTask);

      when(
        () => mockJournalDb.getLinkedEntities(testTask.meta.id),
      ).thenAnswer(
        (_) async => [],
      );

      // Verify the entryKeyBuilder parameter is nullable and compiles
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(testTask),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(LinkedEntriesWidget), findsOneWidget);
    });

    testWidgets('renders empty when no linked entries', (tester) async {
      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => testTask);

      when(
        () => mockJournalDb.getLinkedEntities(testTask.meta.id),
      ).thenAnswer(
        (_) async => [],
      );

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(testTask),
        ),
      );

      await tester.pumpAndSettle();

      // Should render SizedBox.shrink when no entries
      expect(find.byType(LinkedEntriesWidget), findsOneWidget);
    });
  });

  group('LinkedEntriesWidget activeTimerEntryId Tests - ', () {
    setUpAll(() {
      setFakeDocumentsPath();
      registerFallbackValue(FakeMeasurementData());
    });

    setUp(() async {
      mockJournalDb = mockJournalDbWithMeasurableTypes([
        measurableWater,
        measurableChocolate,
      ]);
      mockPersistenceLogic = MockPersistenceLogic();

      final mockTimeService = MockTimeService();
      final mockEditorStateService = MockEditorStateService();
      final mockHealthImport = MockHealthImport();

      getIt
        ..registerSingleton<Directory>(await getApplicationDocumentsDirectory())
        ..registerSingleton<UserActivityService>(UserActivityService())
        ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
        ..registerSingleton<EditorStateService>(mockEditorStateService)
        ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
        ..registerSingleton<LinkService>(MockLinkService())
        ..registerSingleton<HealthImport>(mockHealthImport)
        ..registerSingleton<TimeService>(mockTimeService)
        ..registerSingleton<JournalDb>(mockJournalDb)
        ..registerSingleton<PersistenceLogic>(mockPersistenceLogic);

      when(() => mockEntitiesCacheService.sortedCategories).thenAnswer(
        (_) => [categoryMindfulness],
      );

      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );

      when(() => mockJournalDb.watchConfigFlags()).thenAnswer(
        (_) => Stream<Set<ConfigFlag>>.fromIterable([
          <ConfigFlag>{
            const ConfigFlag(
              name: 'private',
              description: 'Show private entries?',
              status: true,
            ),
          },
        ]),
      );

      when(
        () => mockEditorStateService.getUnsavedStream(
          any(),
          any(),
        ),
      ).thenAnswer(
        (_) => Stream<bool>.fromIterable([false]),
      );

      when(
        mockTimeService.getStream,
      ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([]));
    });

    tearDown(getIt.reset);

    test('activeTimerEntryId parameter defaults to null', () {
      final widget = LinkedEntriesWidget(testTask);

      expect(widget.activeTimerEntryId, isNull);
    });

    test('activeTimerEntryId parameter can be set', () {
      const timerId = 'timer-entry-123';
      final widget = LinkedEntriesWidget(
        testTask,
        activeTimerEntryId: timerId,
      );

      expect(widget.activeTimerEntryId, equals(timerId));
    });

    test('highlightedEntryId and activeTimerEntryId are independent', () {
      const timerId = 'timer-123';
      const highlightId = 'highlight-456';
      final widget = LinkedEntriesWidget(
        testTask,
        activeTimerEntryId: timerId,
        highlightedEntryId: highlightId,
      );

      expect(widget.activeTimerEntryId, equals(timerId));
      expect(widget.highlightedEntryId, equals(highlightId));
    });
  });

  group('LinkedEntriesWidget Layout Tests - ', () {
    setUpAll(() {
      setFakeDocumentsPath();
      registerFallbackValue(FakeMeasurementData());
    });

    setUp(() async {
      mockJournalDb = mockJournalDbWithMeasurableTypes([]);
      mockPersistenceLogic = MockPersistenceLogic();

      final mockTimeService = MockTimeService();
      final mockEditorStateService = MockEditorStateService();
      final mockHealthImport = MockHealthImport();

      getIt
        ..registerSingleton<Directory>(await getApplicationDocumentsDirectory())
        ..registerSingleton<UserActivityService>(UserActivityService())
        ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
        ..registerSingleton<EditorStateService>(mockEditorStateService)
        ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
        ..registerSingleton<LinkService>(MockLinkService())
        ..registerSingleton<HealthImport>(mockHealthImport)
        ..registerSingleton<TimeService>(mockTimeService)
        ..registerSingleton<JournalDb>(mockJournalDb)
        ..registerSingleton<PersistenceLogic>(mockPersistenceLogic);

      when(() => mockEntitiesCacheService.sortedCategories).thenAnswer(
        (_) => [categoryMindfulness],
      );
      when(
        () => mockEntitiesCacheService.getCategoryById(any()),
      ).thenReturn(null);
      when(() => mockEntitiesCacheService.showPrivateEntries).thenReturn(true);
      when(() => mockEntitiesCacheService.getLabelById(any())).thenReturn(null);

      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );

      when(() => mockJournalDb.watchConfigFlags()).thenAnswer(
        (_) => Stream<Set<ConfigFlag>>.fromIterable([
          <ConfigFlag>{
            const ConfigFlag(
              name: 'private',
              description: 'Show private entries?',
              status: true,
            ),
          },
        ]),
      );

      when(
        () => mockEditorStateService.getUnsavedStream(any(), any()),
      ).thenAnswer(
        (_) => Stream<bool>.fromIterable([false]),
      );

      when(
        mockTimeService.getStream,
      ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([]));
    });

    tearDown(getIt.reset);

    final testLink = EntryLink.basic(
      id: 'link-1',
      fromId: testTask.meta.id,
      toId: testTextEntry.meta.id,
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
      vectorClock: null,
    );

    void mockLinkedEntries(List<EntryLink> links) {
      final dbEntries = links.map(_linkedDbEntry).toList();
      final toIds = links.map((l) => l.toId).toList();

      when(
        () => mockJournalDb.linksFromId(any(), any()),
      ).thenReturn(MockSelectable<LinkedDbEntry>(dbEntries));
      when(
        () => mockJournalDb.getJournalEntityIdsSortedByDateFromDesc(any()),
      ).thenAnswer((_) async => toIds);
    }

    testWidgets('shows activity filter bar when entries exist', (
      tester,
    ) async {
      mockLinkedEntries([testLink]);

      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(testTask),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LinkedEntriesActivityFilterBar), findsOneWidget);
    });

    // A check-in with two entries has nothing to filter; its host asks for
    // the bare list, and the entries still render.
    testWidgets('a host can leave the filter bar out', (tester) async {
      mockLinkedEntries([testLink]);
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(testTask, showActivityFilters: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LinkedEntriesActivityFilterBar), findsNothing);
      expect(
        find.byKey(Key('${testTask.meta.id}-${testTextEntry.meta.id}')),
        findsOneWidget,
      );
    });

    // Codex review on #4354: a filter set while the bar was there must not
    // strand cards once the host hides the bar.
    testWidgets('without its bar the list applies no filters', (tester) async {
      mockLinkedEntries([testLink]);
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(testTask, showActivityFilters: false),
        ),
      );
      await tester.pumpAndSettle();
      ProviderScope.containerOf(
            tester.element(find.byType(LinkedEntriesWidget)),
          )
          .read(
            linkedEntriesActivityFilterControllerProvider(
              testTask.meta.id,
            ).notifier,
          )
          .toggle(LinkedEntryActivityFilter.timer);
      await tester.pumpAndSettle();

      expect(find.byType(EntryDetailsWidget), findsOneWidget);
    });

    testWidgets(
      'hideTaskEntries returns SizedBox.shrink when all linked entries are tasks',
      (tester) async {
        final linkedTask = testTask.copyWith(
          meta: testTask.meta.copyWith(
            id: 'linked-task-id',
          ),
        );

        final taskLink = EntryLink.basic(
          id: 'link-task-only',
          fromId: testTask.meta.id,
          toId: linkedTask.meta.id,
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
        );

        mockLinkedEntries([taskLink]);

        when(
          () => mockJournalDb.journalEntityById(linkedTask.meta.id),
        ).thenAnswer((_) async => linkedTask);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            LinkedEntriesWidget(
              testTask,
              hideTaskEntries: true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // No filter bar because all linked entries are tasks
        // and hideTaskEntries=true
        expect(find.byType(LinkedEntriesActivityFilterBar), findsNothing);
      },
    );

    testWidgets('hideTaskEntries shows section when non-task entries exist', (
      tester,
    ) async {
      mockLinkedEntries([testLink]);

      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(
            testTask,
            hideTaskEntries: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Non-task entry exists, so section is shown with filter bar
      expect(find.byType(LinkedEntriesActivityFilterBar), findsOneWidget);
    });

    testWidgets('flagged-only toggle reactively hides non-flagged entries', (
      tester,
    ) async {
      final flaggedEntry = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(
          id: 'flagged-entry-id',
          flag: EntryFlag.import,
        ),
      );

      final flaggedLink = EntryLink.basic(
        id: 'link-flagged',
        fromId: testTask.meta.id,
        toId: flaggedEntry.meta.id,
        createdAt: DateTime(2024, 1, 2),
        updatedAt: DateTime(2024, 1, 2),
        vectorClock: null,
      );

      mockLinkedEntries([testLink, flaggedLink]);

      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);
      when(
        () => mockJournalDb.journalEntityById(flaggedEntry.meta.id),
      ).thenAnswer((_) async => flaggedEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          LinkedEntriesWidget(testTask),
        ),
      );
      await tester.pumpAndSettle();

      Finder entryDetails(String id) => find.byWidgetPredicate(
        (widget) => widget is EntryDetailsWidget && widget.itemId == id,
      );

      // Both linked entries render while the filter is off.
      expect(entryDetails(flaggedEntry.meta.id), findsOneWidget);
      expect(entryDetails(testTextEntry.meta.id), findsOneWidget);

      // Toggling flagged-only on hides the non-flagged entry.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LinkedEntriesWidget)),
      );
      container
          .read(
            showFlaggedOnlyControllerProvider(testTask.meta.id).notifier,
          )
          .setShowFlaggedOnly(value: true);
      await tester.pumpAndSettle();

      expect(entryDetails(flaggedEntry.meta.id), findsOneWidget);
      expect(entryDetails(testTextEntry.meta.id), findsNothing);

      // Toggling it back off restores the non-flagged entry.
      container
          .read(
            showFlaggedOnlyControllerProvider(testTask.meta.id).notifier,
          )
          .setShowFlaggedOnly(value: false);
      await tester.pumpAndSettle();

      expect(entryDetails(flaggedEntry.meta.id), findsOneWidget);
      expect(entryDetails(testTextEntry.meta.id), findsOneWidget);
    });

    testWidgets('filters that hide every entry say so and offer the way back', (
      tester,
    ) async {
      mockLinkedEntries([testLink]);
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(LinkedEntriesWidget(testTask)),
      );
      await tester.pumpAndSettle();

      final messages = tester
          .element(find.byType(LinkedEntriesWidget))
          .messages;
      Finder entryDetails() => find.byWidgetPredicate(
        (widget) =>
            widget is EntryDetailsWidget &&
            widget.itemId == testTextEntry.meta.id,
      );

      // Nothing is narrowed: the entry shows and there is no empty line.
      expect(entryDetails(), findsOneWidget);
      expect(find.text(messages.logbookNoMatchesTitle), findsNothing);

      // The only entry is not flagged, so flagged-only empties the list.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LinkedEntriesWidget)),
      );
      container
          .read(showFlaggedOnlyControllerProvider(testTask.meta.id).notifier)
          .setShowFlaggedOnly(value: true);
      container
          .read(
            linkedEntriesActivityFilterControllerProvider(
              testTask.meta.id,
            ).notifier,
          )
          .toggle(LinkedEntryActivityFilter.audio);
      await tester.pumpAndSettle();

      expect(entryDetails(), findsNothing);
      expect(find.text(messages.logbookNoMatchesTitle), findsOneWidget);
      // The filter bar stays, so the filters can also be undone one by one.
      expect(find.byType(LinkedEntriesActivityFilterBar), findsOneWidget);

      await tester.tap(find.text(messages.projectsClearFilters));
      await tester.pumpAndSettle();

      // Both the flagged-only toggle and the kind set are back to default.
      expect(entryDetails(), findsOneWidget);
      expect(find.text(messages.logbookNoMatchesTitle), findsNothing);
      expect(
        container.read(showFlaggedOnlyControllerProvider(testTask.meta.id)),
        isFalse,
      );
      expect(
        container.read(
          linkedEntriesActivityFilterControllerProvider(testTask.meta.id),
        ),
        LinkedEntryActivityFilter.values.toSet(),
      );
    });

    testWidgets('entries the list never draws do not count as filtered out', (
      tester,
    ) async {
      EntryLink linkTo(String id) => EntryLink.basic(
        id: 'link-$id',
        fromId: testTask.meta.id,
        toId: id,
        createdAt: DateTime(2024, 1, 2),
        updatedAt: DateTime(2024, 1, 2),
        vectorClock: null,
      );
      AiResponseEntry response(String id, AiResponseType type) =>
          AiResponseEntry(
            meta: testTextEntry.meta.copyWith(id: id),
            data: AiResponseData(
              model: 'test-model',
              systemMessage: '',
              prompt: '',
              thoughts: '',
              response: '## Summary\nCount the sardines\n\n## Prompt\nDo it',
              type: type,
            ),
          );
      final deleted = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(
          id: 'deleted-entry',
          deletedAt: DateTime(2024, 1, 3),
        ),
      );
      final analysis = response('analysis', AiResponseType.imageAnalysis);
      final prompt = response('prompt', AiResponseType.promptGeneration);

      Future<void> pumpWith(List<JournalEntity> entries) async {
        mockLinkedEntries([for (final e in entries) linkTo(e.meta.id)]);
        for (final e in entries) {
          when(
            () => mockJournalDb.journalEntityById(e.meta.id),
          ).thenAnswer((_) async => e);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            LinkedEntriesWidget(testTask, hideTaskEntries: true),
          ),
        );
        await tester.pumpAndSettle();
        ProviderScope.containerOf(
              tester.element(find.byType(LinkedEntriesWidget)),
            )
            .read(
              linkedEntriesActivityFilterControllerProvider(
                testTask.meta.id,
              ).notifier,
            )
            .toggle(LinkedEntryActivityFilter.code);
        await tester.pumpAndSettle();
      }

      // A deleted entry and a transcript-style response are never drawn, so
      // with Code off there is nothing the filter took away.
      await pumpWith([deleted, analysis]);
      final messages = tester
          .element(find.byType(LinkedEntriesWidget))
          .messages;
      expect(find.text(messages.logbookNoMatchesTitle), findsNothing);

      // A coding prompt is drawn, so switching Code off does empty the list.
      // The linked task beside it has its own section and is not drawn here,
      // so it does not count as an entry that still matches.
      final linkedTask = testTask.copyWith(
        meta: testTask.meta.copyWith(id: 'linked-task'),
      );
      await pumpWith([deleted, analysis, prompt, linkedTask]);
      expect(find.text(messages.logbookNoMatchesTitle), findsOneWidget);
    });

    testWidgets('below an imported post stands what the user added, not the '
        'photos the post shows itself', (tester) async {
      final photo = testImageEntry.copyWith(
        meta: testImageEntry.meta.copyWith(id: 'photo'),
      );
      final post = socialPostEntry(
        data: const SocialPostData(
          platform: SocialPlatform.facebook,
          mediaIds: ['photo'],
        ),
      );
      final added = [photo, testTextEntry];
      mockLinkedEntries([
        for (final entry in added)
          EntryLink.basic(
            id: 'link-${entry.meta.id}',
            fromId: post.meta.id,
            toId: entry.meta.id,
            createdAt: DateTime(2024, 1, 2),
            updatedAt: DateTime(2024, 1, 2),
            vectorClock: null,
          ),
      ]);
      for (final entry in added) {
        when(
          () => mockJournalDb.journalEntityById(entry.meta.id),
        ).thenAnswer((_) async => entry);
      }

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(LinkedEntriesWidget(post)),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widgetList<EntryDetailsWidget>(find.byType(EntryDetailsWidget))
            .map((it) => it.itemId),
        [testTextEntry.meta.id],
      );
      expect(find.byType(LinkedEntriesActivityFilterBar), findsNothing);
    });

    for (final eventsEnabled in [false, true]) {
      testWidgets('a linked event counts as a match only while Events is '
          '${eventsEnabled ? 'on' : 'off'}, as only then is it drawn', (
        tester,
      ) async {
        EntryLink linkTo(String id) => EntryLink.basic(
          id: 'link-$id',
          fromId: testTask.meta.id,
          toId: id,
          createdAt: DateTime(2024, 1, 2),
          updatedAt: DateTime(2024, 1, 2),
          vectorClock: null,
        );
        mockLinkedEntries([
          linkTo(testTextEntry.meta.id),
          linkTo(testRehearsalEvent.meta.id),
        ]);
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);
        when(
          () => mockJournalDb.journalEntityById(testRehearsalEvent.meta.id),
        ).thenAnswer((_) async => testRehearsalEvent);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            LinkedEntriesWidget(testTask),
            overrides: [
              configFlagProvider(
                enableEventsFlag,
              ).overrideWith((ref) => Stream.value(eventsEnabled)),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Timer off hides the text entry; the event has no kind of its own.
        ProviderScope.containerOf(
              tester.element(find.byType(LinkedEntriesWidget)),
            )
            .read(
              linkedEntriesActivityFilterControllerProvider(
                testTask.meta.id,
              ).notifier,
            )
            .toggle(LinkedEntryActivityFilter.timer);
        await tester.pumpAndSettle();

        final messages = tester
            .element(find.byType(LinkedEntriesWidget))
            .messages;
        expect(
          find.text(messages.logbookNoMatchesTitle),
          eventsEnabled ? findsNothing : findsOneWidget,
        );
      });
    }
  });
}
