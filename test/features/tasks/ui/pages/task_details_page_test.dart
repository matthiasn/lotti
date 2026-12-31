import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/ui/ai_summary_card.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposals_section_part.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/query/query_ask_button.dart';
import 'package:lotti/features/agents/ui/query/query_chat_pane.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_animation.dart';
import 'package:lotti/features/checklist/ui/correction_undo_snackbar.dart';
import 'package:lotti/features/design_system/components/empty_states/design_system_empty_state.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/features/github/ui/task_pull_requests_section.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/features/journal/ui/widgets/entry_detail_linked_from.dart';
import 'package:lotti/features/journal/ui/widgets/linked_entries_with_timer.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_origin_scroll_anchor.dart';
import 'package:lotti/features/tasks/state/linked_task_draft_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_body.dart';
import 'package:lotti/features/tasks/ui/header/desktop_task_header_connector.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_tasks_widget.dart';
import 'package:lotti/features/tasks/ui/pages/task_details_page.dart';
import 'package:lotti/features/tasks/ui/task_form.dart';
import 'package:lotti/features/tasks/ui/widgets/task_action_bar.dart';
import 'package:lotti/features/tasks/ui/widgets/task_first_run_actions.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/health_import.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/link_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/widgets/layout/empty_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../helpers/fake_linked_entries_controller.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/path_provider.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../helpers/task_progress_test_controller.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../agents/ui/evolution/widgets/evolution_recorder_test_utils.dart';
import '../../../github/linked_pull_request_overrides.dart';
import '../../shown_items_stub.dart';
import 'task_details_page_test_helpers.dart';

/// Serves a fixed entry so a link target resolves without a database.
class _FixedEntryController extends EntryController {
  new(this._entry);

  final JournalEntity _entry;

  @override
  Future<EntryState?> build() async {
    return EntryState.saved(
      entryId: id,
      entry: _entry,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
    );
  }
}

/// A task that can change mid-test, the way adding a checklist changes it.
class _MutableTask extends _FixedEntryController {
  new(super._entry);

  void emit(Task task) => state = AsyncData(
    EntryState.saved(
      entryId: id,
      entry: task,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
    ),
  );
}

/// A [FakeLinkedEntriesController] whose links can change mid-test, the way
/// "Write a note" changes them mid-session.
class _MutableLinkedEntries extends FakeLinkedEntriesController {
  void emit(List<EntryLink> next) => state = AsyncData(next);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var mockJournalDb = MockJournalDb();
  var mockPersistenceLogic = MockPersistenceLogic();
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockEntitiesCacheService = MockEntitiesCacheService();

  void registerTaskDetailsFallbacks() {
    setFakeDocumentsPath();
    registerFallbackValue(FakeMeasurementData());
  }

  /// Registers the full GetIt service graph the [TaskDetailsPage] needs and
  /// installs the common Mocktail stubs. Groups share this body; the few
  /// scenario-specific differences are expressed as parameters:
  ///
  /// * [measurables] — measurable types the [MockJournalDb] knows about
  ///   (defaults to water + chocolate). The null/non-task group registers none.
  /// * [categories] — value returned by `sortedCategories` (defaults to
  ///   `[categoryMindfulness]`). The null group returns an empty list.
  /// * [stubTaskEntity] — when true, `journalEntityById(testTask)` resolves to
  ///   [testTask] (most groups). The first widget-test group stubs it per test
  ///   instead, so it passes false.
  /// * [stubLinkedAndMeasurements] — when true, stubs `getLinkedEntities`,
  ///   `getMeasurableDataTypeById`, and `getMeasurementsByType`. The null group
  ///   needs none of these.
  /// * [watchConfigPrivate] — when true, `watchConfigFlags` emits the `private`
  ///   flag; the null group emits an empty set.
  /// * [linkedEntities] — entities `getLinkedEntities` resolves to (defaults to
  ///   one text entry). The off-screen-card tests pass several so the sliver
  ///   below the AI card is tall enough to scroll the card past the viewport
  ///   top.
  Future<void> registerTaskDetailsServices({
    List<MeasurableDataType>? measurables,
    List<CategoryDefinition>? categories,
    List<JournalEntity>? linkedEntities,
    bool stubTaskEntity = true,
    bool stubLinkedAndMeasurements = true,
    bool watchConfigPrivate = true,
  }) async {
    // `categoryMindfulness` / `measurableWater` are runtime `final`s, so the
    // defaults are resolved here rather than in the parameter list (which
    // would require compile-time constants).
    final resolvedMeasurables =
        measurables ?? [measurableWater, measurableChocolate];
    final resolvedCategories = categories ?? [categoryMindfulness];

    mockJournalDb = mockJournalDbWithMeasurableTypes(resolvedMeasurables);
    mockPersistenceLogic = MockPersistenceLogic();

    final mockTimeService = MockTimeService();
    final mockEditorStateService = MockEditorStateService();
    final mockHealthImport = MockHealthImport();
    final mockUserActivityService = MockUserActivityService();
    when(mockUserActivityService.updateActivity).thenReturn(null);

    getIt
      ..registerSingleton<Directory>(await getApplicationDocumentsDirectory())
      ..registerSingleton<UserActivityService>(mockUserActivityService)
      ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
      ..registerSingleton<EditorStateService>(mockEditorStateService)
      ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
      ..registerSingleton<LinkService>(MockLinkService())
      ..registerSingleton<HealthImport>(mockHealthImport)
      ..registerSingleton<TimeService>(mockTimeService)
      ..registerSingleton<JournalDb>(mockJournalDb)
      ..registerSingleton<PersistenceLogic>(mockPersistenceLogic);

    when(() => mockEntitiesCacheService.sortedCategories).thenAnswer(
      (_) => resolvedCategories,
    );
    when(
      () => mockEntitiesCacheService.sortedLabels,
    ).thenReturn(<LabelDefinition>[]);
    when(() => mockEntitiesCacheService.getLabelById(any())).thenReturn(null);

    when(() => mockUpdateNotifications.updateStream).thenAnswer(
      (_) => Stream<Set<String>>.fromIterable([]),
    );

    when(() => mockJournalDb.watchConfigFlags()).thenAnswer(
      (_) => Stream<Set<ConfigFlag>>.fromIterable([
        if (watchConfigPrivate)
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
    when(() => mockEditorStateService.entryIsUnsaved(any())).thenReturn(false);

    when(
      mockTimeService.getStream,
    ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([]));

    if (stubLinkedAndMeasurements) {
      when(
        () => mockJournalDb.getMeasurableDataTypeById(
          '83ebf58d-9cea-4c15-a034-89c84a8b8178',
        ),
      ).thenAnswer((_) async => measurableWater);
      when(
        () => mockJournalDb.getLinkedEntities(testTask.meta.id),
      ).thenAnswer(
        (_) async => linkedEntities ?? [testTextEntry],
      );
      when(
        () => mockJournalDb.getMeasurementsByType(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
          type: '83ebf58d-9cea-4c15-a034-89c84a8b8178',
        ),
      ).thenAnswer((_) async => []);
    }

    if (stubTaskEntity) {
      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => testTask);
    }

    // Ensure ThemingController dependencies are registered.
    ensureThemingServicesRegistered();
  }

  group('TaskDetailPage Widget Tests - ', () {
    setUpAll(registerTaskDetailsFallbacks);

    // This group stubs journalEntityById per test, so leave it unstubbed here.
    setUp(() => registerTaskDetailsServices(stubTaskEntity: false));
    tearDown(getIt.reset);

    testWidgets('Ask keeps the task details mounted while its chat is open', (
      tester,
    ) async {
      setTestSurfaceSize(tester, phoneMediaQueryData.size);
      final scope = QueryScope(kind: QueryScopeKind.task, id: testTask.id);
      when(
        () => mockJournalDb.journalEntityById(testTask.id),
      ).thenAnswer((_) async => testTask);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          TaskDetailsPage(taskId: testTask.id),
          overrides: [
            ...hTaskDetailsPageOverrides(),
            queryChatEnabledProvider.overrideWithValue(true),
            queryChatTargetProvider(scope).overrideWith(
              (ref) async => QueryChatTarget(
                scope: scope,
                label: testTask.data.title,
                agent: null,
              ),
            ),
            configFlagProvider(
              'private',
            ).overrideWith((ref) => Stream.value(false)),
            chatRecorderControllerProvider.overrideWith(
              TranscriptEmittingController.new,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // The page hands the chat its entry view: journal's details, without a
      // back button of its own.
      final companion = tester.widget<QueryCompanion>(
        find.byType(QueryCompanion),
      );
      final view = companion.entryViewBuilder('entry-1') as EntryDetailsPage;
      expect(view.itemId, 'entry-1');
      expect(view.showBackButton, isFalse);
      // Chat's entry is the agent card's header disc, not the app bar.
      expect(find.byType(QueryAskButton), findsNothing);
      final taskActions = tester.element(find.byType(TaskActionBar));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDetailsPage)),
      );
      void openChat() =>
          container.read(queryPaneOpenProvider(scope).notifier).open = true;
      openChat();
      await tester.pumpAndSettle();
      expect(
        tester.widget<QueryChatPane>(find.byType(QueryChatPane)).scope,
        scope,
      );
      expect(find.byType(TaskActionBar), findsOneWidget);
      expect(tester.element(find.byType(TaskActionBar)), same(taskActions));
      await tester.tap(
        find.descendant(
          of: find.byType(QueryChatPane),
          matching: find.byIcon(LottiIcons.back),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(QueryChatPane), findsNothing);
      expect(find.text(testTask.data.title), findsOneWidget);
      openChat();
      await tester.pumpAndSettle();
      final chatState = tester.state(find.byType(QueryChatPane));
      when(
        () => mockJournalDb.journalEntityById(testTask.id),
      ).thenAnswer((_) async => null);
      container.invalidate(entryControllerProvider(testTask.id));
      await tester.pumpAndSettle();
      expect(find.byType(TaskActionBar), findsNothing);
      expect(tester.state(find.byType(QueryChatPane)), same(chatState));
      await tester.tap(
        find.descendant(
          of: find.byType(QueryChatPane),
          matching: find.byIcon(LottiIcons.back),
        ),
      );
      await tester.pumpAndSettle();
      expect(container.read(queryPaneOpenProvider(scope)), isFalse);
      expect(find.byType(QueryChatPane), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets(
      "anchors its scroll for the recording strip's way back, under its own "
      "route and on the page's own scroll controller",
      (tester) async {
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async => testTask);
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              linkedEntriesControllerProvider(
                testTask.meta.id,
              ).overrideWith(FakeLinkedEntriesController.new),
              taskAgentProvider.overrideWith((ref, id) async => null),
            ],
          ),
        );
        await tester.pumpAndSettle();

        final anchor = tester.widget<RecordingOriginScrollAnchor>(
          find.byType(RecordingOriginScrollAnchor),
        );
        expect(anchor.route, '/tasks/${testTask.meta.id}');
        final scrollView = tester.widget<CustomScrollView>(
          find.descendant(
            of: find.byType(RecordingOriginScrollAnchor),
            matching: find.byType(CustomScrollView),
          ),
        );
        expect(scrollView.controller, same(anchor.controller));
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'a first-run task fills the remaining viewport and narrows the column, '
      'so the group is composed rather than stacked at the top of a blank page',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async => blank);
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              // Blank task *data* is not enough. `watchTaskIsFirstRun` also
              // needs "no linked entries", and it treats an unresolved
              // provider as unknown — the real controller reads through
              // `JournalDb.linksFromId`, a Drift selectable this harness does
              // not answer, so it lands in AsyncError and nothing first-run
              // renders. Without this the test asserted the ordinary layout
              // and passed.
              linkedEntriesControllerProvider(
                testTask.meta.id,
              ).overrideWith(FakeLinkedEntriesController.new),
              taskAgentProvider.overrideWith((ref, id) async => null),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byType(TaskFirstRunActions),
          findsOneWidget,
          reason: 'the layout under test only applies in the first-run state',
        );

        // The first content sliver claims the rest of the viewport instead of
        // taking its child's height, which is what turns the leftover space
        // into margin above and below.
        expect(find.byType(SliverLayoutBuilder), findsWidgets);

        final constraints = tester
            .widgetList<ConstrainedBox>(
              find.descendant(
                of: find.byType(SliverLayoutBuilder),
                matching: find.byType(ConstrainedBox),
              ),
            )
            .map((box) => box.constraints)
            .toList();
        expect(
          constraints.any((c) => c.minHeight > 0),
          isTrue,
          reason:
              'a minHeight floor, not a fixed height — a long title or a '
              'large text scale must still grow and scroll',
        );
        expect(
          constraints.any((c) => c.maxWidth == TaskFirstRunActions.maxWidth),
          isTrue,
          reason:
              'the column adopts the block measure so the field, the chip '
              'lane and the card share one right edge',
        );
      },
    );

    testWidgets(
      'a brand-new task holds its loading shell until the first-run question '
      'is answered, instead of painting the established layout and collapsing '
      'into the first-run one a frame later',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async => blank);

        // The agent lookup a freshly created task waits on. Held open so the
        // page is observed in exactly the state that used to flash.
        final agent = Completer<AgentDomainEntity?>();
        addTearDown(() {
          if (!agent.isCompleted) agent.complete(null);
        });

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              linkedEntriesControllerProvider(
                testTask.meta.id,
              ).overrideWith(FakeLinkedEntriesController.new),
              taskAgentProvider.overrideWith((ref, id) => agent.future),
            ],
          ),
        );
        // Enough frames for the entry itself to load — the task is on hand,
        // only the first-run question is outstanding.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(
          find.byType(DesktopTaskHeaderConnector),
          findsNothing,
          reason: 'no content may paint before its layout is decided',
        );
        expect(
          find.byType(AiSummaryCard),
          findsNothing,
          reason:
              'the established layout painting first is the flash: the card '
              'appeared, then the page narrowed and swapped it for the block',
        );
        expect(find.byType(TaskFirstRunActions), findsNothing);

        agent.complete(null);
        await tester.pumpAndSettle();

        // …and the answer lands directly on the final layout.
        expect(find.byType(TaskFirstRunActions), findsOneWidget);
        expect(find.byType(AiSummaryCard), findsOneWidget);
      },
    );

    testWidgets(
      'a first-run task drops the History header but keeps the entry-stream '
      'widgets, so reverse-linked entries stay reachable',
      (tester) async {
        // `watchTaskIsFirstRun` examines only OUTGOING links, so a blank task
        // can still carry entries that link TO it. Hiding the whole history
        // subtree on first-run would disappear those with no way to expand —
        // the bare stream (which renders nothing when truly empty) must stay.
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async => blank);
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              linkedEntriesControllerProvider(
                testTask.meta.id,
              ).overrideWith(FakeLinkedEntriesController.new),
              taskAgentProvider.overrideWith((ref, id) async => null),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TaskFirstRunActions), findsOneWidget);
        expect(find.text('History'), findsNothing);
        expect(
          find.byType(LinkedEntriesWithTimer, skipOffstage: false),
          findsOneWidget,
        );
        expect(
          find.byType(LinkedFromEntriesWidget, skipOffstage: false),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'first content releases the composed fill through the animated exit — '
      'the measuring branch unmounts after the transition instead of the '
      'page snapping in one frame',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async => blank);
        final links = _MutableLinkedEntries();
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              linkedEntriesControllerProvider(
                testTask.meta.id,
              ).overrideWith(() => links),
              taskAgentProvider.overrideWith((ref, id) async => null),
              // The link target must RESOLVE for first-run to end: an
              // unresolved target reads as unknown, not as content.
              entryControllerProvider(
                testTextEntry.meta.id,
              ).overrideWith(() => _FixedEntryController(testTextEntry)),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SliverLayoutBuilder), findsWidgets);

        // The first note lands: the page leaves first-run, the measure and
        // the optical-centre anchoring animate out, and — this is the line
        // under test — the AnimatedContainer's onEnd swaps the sliver to the
        // plain adapter so ordinary scrolling stops paying the
        // layout-builder's rebuild-on-scroll cost.
        links.emit([
          EntryLink.basic(
            id: 'link-1',
            fromId: blank.meta.id,
            toId: testTextEntry.meta.id,
            createdAt: DateTime(2026, 8, 4),
            updatedAt: DateTime(2026, 8, 4),
            vectorClock: null,
          ),
        ]);
        await tester.pumpAndSettle();

        expect(find.byType(TaskFirstRunActions), findsNothing);
        expect(
          find.byType(SliverLayoutBuilder),
          findsNothing,
          reason:
              'after the release animation completes the measuring branch '
              'must be gone — it rebuilds on every scroll tick',
        );
      },
    );

    testWidgets(
      'the first checklist of a blank task keeps its open field, and what is '
      'typed in it, while the page leaves the first-run layout',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );
        stubListedItemsNameTheirChecklist(mockJournalDb, () => const []);
        when(() => mockJournalDb.journalEntityById('checklist-new')).thenAnswer(
          (_) async => JournalEntity.checklist(
            meta: testTask.meta.copyWith(id: 'checklist-new'),
            data: ChecklistData(
              title: 'Todos',
              linkedChecklistItems: const [],
              linkedTasks: [testTask.id],
            ),
          ),
        );
        final task = _MutableTask(blank);
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              entryControllerProvider(testTask.id).overrideWith(() => task),
              linkedEntriesControllerProvider(
                testTask.id,
              ).overrideWith(_MutableLinkedEntries.new),
              taskAgentProvider.overrideWith((ref, id) async => null),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TaskFirstRunActions), findsOneWidget);

        ProviderScope.containerOf(tester.element(find.byType(TaskDetailsPage)))
            .read(taskFocusControllerProvider(testTask.id).notifier)
            .publishNewChecklistFocus('checklist-new');
        task.emit(
          blank.copyWith(
            data: blank.data.copyWith(checklistIds: const ['checklist-new']),
          ),
        );
        await tester.pump();
        await tester.pump();
        await tester.pump();
        final field = find.byKey(ChecklistCardKeys.addField);
        await tester.enterText(field, 'Count the eggs');
        expect(find.byType(SliverLayoutBuilder), findsWidgets);

        // Not settled: the field's cursor keeps blinking.
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(find.byType(SliverLayoutBuilder), findsNothing);
        expect(find.byType(TaskFirstRunActions), findsNothing);
        expect(field, findsOneWidget);
        final editable = tester.widget<EditableText>(
          find.descendant(of: field, matching: find.byType(EditableText)),
        );
        expect(editable.controller.text, 'Count the eggs');
        expect(editable.focusNode.hasFocus, isTrue);
      },
    );

    testWidgets(
      'removing the only content returns the task to first-run and re-mounts '
      'the composed fill',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async => blank);
        final links = _MutableLinkedEntries();
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              linkedEntriesControllerProvider(
                testTask.meta.id,
              ).overrideWith(() => links),
              taskAgentProvider.overrideWith((ref, id) async => null),
              entryControllerProvider(
                testTextEntry.meta.id,
              ).overrideWith(() => _FixedEntryController(testTextEntry)),
            ],
          ),
        );
        await tester.pumpAndSettle();

        links.emit([
          EntryLink.basic(
            id: 'link-1',
            fromId: blank.meta.id,
            toId: testTextEntry.meta.id,
            createdAt: DateTime(2026, 8, 4),
            updatedAt: DateTime(2026, 8, 4),
            vectorClock: null,
          ),
        ]);
        await tester.pumpAndSettle();
        expect(find.byType(SliverLayoutBuilder), findsNothing);

        // The note is unlinked again: the page is empty once more, so the
        // first sliver must switch back to its measuring branch rather than
        // stay on the plain adapter it settled into.
        links.emit(const []);
        await tester.pumpAndSettle();

        expect(find.byType(TaskFirstRunActions), findsOneWidget);
        expect(find.byType(SliverLayoutBuilder), findsWidgets);
      },
    );

    testWidgets('a task that no longer exists says so', (tester) async {
      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          TaskDetailsPage(taskId: testTask.id),
          overrides: hTaskDetailsPageOverrides(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        tester
            .widget<DesignSystemEmptyState>(find.byType(DesignSystemEmptyState))
            .title,
        'This task no longer exists',
      );
    });

    testWidgets(
      'a failed load says it failed — never that the task is gone — and '
      'tries again',
      (tester) async {
        var reads = 0;
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async {
          reads++;
          throw StateError('database unavailable');
        });

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: hTaskDetailsPageOverrides(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text("Couldn't load this task"), findsOneWidget);
        expect(find.text('This task no longer exists'), findsNothing);

        await tester.tap(find.text('Try again'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(reads, 2);
      },
    );

    testWidgets('while the task loads, the page keeps its quiet shell', (
      tester,
    ) async {
      final pending = Completer<JournalEntity?>();
      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) => pending.future);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          TaskDetailsPage(taskId: testTask.id),
          overrides: hTaskDetailsPageOverrides(),
        ),
      );
      await tester.pump();

      expect(find.byType(EmptyScaffoldWithTitle), findsOneWidget);
      expect(find.byType(DesignSystemEmptyState), findsNothing);
    });

    testWidgets('Task Entry is rendered', (tester) async {
      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => testTask);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          TaskDetailsPage(taskId: testTask.id),
          overrides: [
            ...hTaskDetailsPageOverrides(),
            // One hour logged against the fixture's four-hour estimate.
            taskProgressControllerProvider(testTask.id).overrideWith(
              () => TestTaskProgressController(
                progress: const Duration(hours: 1),
                estimate: const Duration(hours: 4),
              ),
            ),
          ],
        ),
      );

      await tester.pump();

      await tester.pump(const Duration(milliseconds: 300));

      // The header's estimate tag reads the tracked time against the
      // estimate, bar included.
      final estimateTag = find.byKey(
        const ValueKey('task-estimate-summary-tag'),
      );
      expect(
        find.descendant(of: estimateTag, matching: find.text('1h of 4h')),
        findsOneWidget,
      );
      final progressBar = tester.widget<LinearProgressIndicator>(
        find.descendant(
          of: estimateTag,
          matching: find.byType(LinearProgressIndicator),
        ),
      );
      expect(progressBar.value, 0.25);

      // test task title is displayed once (inside the new desktop header).
      expect(find.text(testTask.data.title), findsOneWidget);

      // The legacy FAB has been replaced by the sticky TaskActionBar
      // pinned at the bottom of the page.
      expect(find.byType(TaskActionBar), findsOneWidget);
      expect(find.byType(AiRunningDecoderBars), findsOneWidget);

      // Background matches sidebar / Figma background/01.
      final scaffold = tester.widget<Scaffold>(
        find
            .descendant(
              of: find.byType(TaskDetailsPage),
              matching: find.byType(Scaffold),
            )
            .first,
      );
      final context = tester.element(find.byType(TaskDetailsPage));
      expect(
        scaffold.backgroundColor,
        context.designTokens.colors.background.level01,
      );
      // Scaffold no longer hosts a FAB; the action bar sits in the body
      // Stack so it stacks correctly with the AI overlay above it.
      expect(scaffold.floatingActionButton, isNull);
    });

    testWidgets(
      'wraps task scaffold in a nested ScaffoldMessenger on every platform '
      'so toasts float above the sticky action bar instead of the screen '
      'bottom edge',
      (tester) async {
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async => testTask);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: withServiceOverrides(hTaskDetailsPageOverrides()),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // The nested messenger is mounted inside the TaskDetailsPage
        // subtree, so a context resolving via ScaffoldMessenger.of from
        // within the page (e.g. from TaskActionBar) hits the nested one
        // and SnackBars float above the sticky action bar — not at the
        // screen / window bottom owned by the outer/root messenger.
        final nestedFinder = find.descendant(
          of: find.byType(TaskDetailsPage),
          matching: find.byType(ScaffoldMessenger),
        );
        expect(nestedFinder, findsOneWidget);
        expect(
          find.descendant(
            of: nestedFinder,
            matching: find.byType(CorrectionCaptureToastListener),
          ),
          findsOneWidget,
        );

        final nestedMessengerState = tester.state<ScaffoldMessengerState>(
          nestedFinder,
        );
        final innerContext = tester.element(find.byType(TaskActionBar));
        expect(
          ScaffoldMessenger.of(innerContext),
          same(nestedMessengerState),
        );
      },
    );
  });

  group('TaskDetailsPage Auto-Scroll Tests - ', () {
    setUpAll(registerTaskDetailsFallbacks);

    setUp(registerTaskDetailsServices);
    tearDown(getIt.reset);

    testWidgets('focus intent triggers scroll to entry', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          TaskDetailsPage(taskId: testTask.id),
          overrides: withServiceOverrides(hTaskDetailsPageOverrides()),
        ),
      );

      // Allow scroll retry/backoff to complete and clear intent over multiple frames
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      // Publish focus intent
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDetailsPage)),
      );

      container
          .read(taskFocusControllerProvider(testTask.id).notifier)
          .publishTaskFocus(
            entryId: testTextEntry.meta.id,
          );

      await tester.pump();

      await tester.pump(const Duration(milliseconds: 300));
      for (
        var i = 0;
        i < 20 &&
            container.read(taskFocusControllerProvider(testTask.id)) != null;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      // Verify intent was cleared after consumption
      final intent = container.read(
        taskFocusControllerProvider(testTask.id),
      );
      expect(intent, isNull);
    });

    testWidgets('pre-existing intent handled on page build', (tester) async {
      // Create a container and publish intent before building the page
      final container = ProviderContainer(
        overrides: withServiceOverrides(hTaskDetailsPageOverrides()),
      );

      container
          .read(taskFocusControllerProvider(testTask.id).notifier)
          .publishTaskFocus(
            entryId: testTextEntry.meta.id,
          );

      // Verify intent exists
      final intentBefore = container.read(
        taskFocusControllerProvider(testTask.id),
      );
      expect(intentBefore, isNotNull);
      expect(intentBefore!.entryId, equals(testTextEntry.meta.id));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: makeTestableWidget2(
            TaskDetailsPage(taskId: testTask.id),
          ),
        ),
      );

      await tester.pump();

      await tester.pump(const Duration(milliseconds: 300));
      for (
        var i = 0;
        i < 20 &&
            container.read(taskFocusControllerProvider(testTask.id)) != null;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      // Verify intent was cleared after handling
      final intentAfter = container.read(
        taskFocusControllerProvider(testTask.id),
      );
      expect(intentAfter, isNull);

      container.dispose();
    });

    testWidgets(
      'the history section is expanded by default and folds away from its '
      'header',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              ...hLinkedEntriesOverrides(),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        // Expanded by default: the log a reader came for is on screen with
        // no click, under its header.
        expect(find.text('History'), findsOneWidget);
        expect(
          find.byType(LinkedEntriesWithTimer, skipOffstage: false),
          findsOneWidget,
        );

        // The header folds it away — the disclosure exists to put a long log
        // aside, not to hide it in the first place.
        await tester.tap(find.text('History'), warnIfMissed: false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.byType(LinkedEntriesWithTimer, skipOffstage: false),
          findsNothing,
        );

        // And back again from the same header.
        await tester.tap(find.text('History'), warnIfMissed: false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.byType(LinkedEntriesWithTimer, skipOffstage: false),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'an entry focus intent force-expands the collapsed history',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: [
              ...hTaskDetailsPageOverrides(),
              ...hLinkedEntriesOverrides(),
            ],
          ),
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        // Fold the history away first — the default is expanded, so the
        // force-expand path only exists for a reader who closed it.
        await tester.tap(find.text('History'), warnIfMissed: false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.byType(LinkedEntriesWithTimer, skipOffstage: false),
          findsNothing,
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(TaskDetailsPage)),
        );
        container
            .read(taskFocusControllerProvider(testTask.id).notifier)
            .publishTaskFocus(entryId: testTextEntry.meta.id);

        await tester.pump();
        for (
          var i = 0;
          i < 20 &&
              container.read(taskFocusControllerProvider(testTask.id)) != null;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        // A collapsed section has no mounted entry keys to scroll to, so the
        // intent must have opened it.
        expect(
          find.byType(LinkedEntriesWithTimer, skipOffstage: false),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'pull requests focus intent scrolls the Pull requests section into '
      'view',
      (tester) async {
        tester.view.physicalSize = const Size(800, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: withServiceOverrides([
              ...hTaskDetailsPageOverrides(),
              ...linkedPullRequestOverrides(testTask.id),
            ]),
          ),
        );
        await tester.pumpAndSettle();

        final section = find.byType(
          TaskPullRequestsSection,
          skipOffstage: false,
        );
        expect(section, findsOneWidget);
        // The page's own scroller: the one the section sits in.
        final position = Scrollable.of(tester.element(section)).position;
        expect(position.pixels, 0);
        final before = tester.getTopLeft(section).dy;
        final viewportBottom = tester.view.physicalSize.height;
        expect(before, greaterThan(0.1 * viewportBottom));

        final container = ProviderScope.containerOf(
          tester.element(find.byType(TaskDetailsPage)),
        );
        container
            .read(taskFocusControllerProvider(testTask.id).notifier)
            .publishPullRequestsFocus();
        for (
          var i = 0;
          i < 10 &&
              container.read(taskFocusControllerProvider(testTask.id)) != null;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();

        expect(
          container.read(taskFocusControllerProvider(testTask.id)),
          isNull,
        );
        // Brought up towards the top, by exactly the distance scrolled.
        expect(position.pixels, greaterThan(0));
        final top = tester.getTopLeft(section).dy;
        expect(top, closeTo(before - position.pixels, 0.5));
        expect(top, greaterThanOrEqualTo(0));
        expect(top, lessThan(viewportBottom));
      },
    );

    testWidgets(
      'documents focus intent scrolls the Documents section into view',
      (tester) async {
        tester.view.physicalSize = const Size(800, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: withServiceOverrides([
              ...hTaskDetailsPageOverrides(),
              taskDocumentsEnabledProvider.overrideWithValue(true),
              taskDocumentsProvider(
                testTask.id,
              ).overrideWith(
                (ref) => [
                  taskDocumentEntry(clock: {'a': 1}),
                ],
              ),
            ]),
          ),
        );
        await tester.pumpAndSettle();

        final section = find.byType(
          TaskDocumentsSection,
          skipOffstage: false,
        );
        expect(section, findsOneWidget);
        final position = Scrollable.of(tester.element(section)).position;
        expect(position.pixels, 0);
        final before = tester.getTopLeft(section).dy;
        final viewportBottom = tester.view.physicalSize.height;
        expect(before, greaterThan(0.1 * viewportBottom));

        final container = ProviderScope.containerOf(
          tester.element(find.byType(TaskDetailsPage)),
        );
        container
            .read(taskFocusControllerProvider(testTask.id).notifier)
            .publishDocumentsFocus();
        for (
          var i = 0;
          i < 10 &&
              container.read(taskFocusControllerProvider(testTask.id)) != null;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();

        expect(
          container.read(taskFocusControllerProvider(testTask.id)),
          isNull,
        );
        expect(position.pixels, greaterThan(0));
        final top = tester.getTopLeft(section).dy;
        expect(top, closeTo(before - position.pixels, 0.5));
        expect(top, greaterThanOrEqualTo(0));
        expect(top, lessThan(viewportBottom));
      },
    );

    for (final (name, add, shown) in [
      (
        'an empty linked task',
        (ProviderContainer container) async {
          container.read(linkedTaskDraftProvider(testTask.id).notifier).add();
          container
              .read(taskFocusControllerProvider(testTask.id).notifier)
              .publishLinkedTaskDraftFocus();
        },
        find.byKey(LinkedTasksKeys.draft, skipOffstage: false),
      ),
      (
        'a new checklist',
        (ProviderContainer container) async {
          container
              .read(taskFocusControllerProvider(testTask.id).notifier)
              .publishNewChecklistFocus('checklist-new');
        },
        find.byKey(ChecklistCardKeys.addField, skipOffstage: false),
      ),
    ]) {
      testWidgets('$name just added is scrolled into view', (tester) async {
        tester.view.physicalSize = const Size(800, 300);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final task = testTask.copyWith(
          data: testTask.data.copyWith(checklistIds: const ['checklist-new']),
        );
        when(
          () => mockJournalDb.journalEntityById(testTask.id),
        ).thenAnswer((_) async => task);
        stubListedItemsNameTheirChecklist(mockJournalDb, () => const []);
        when(() => mockJournalDb.journalEntityById('checklist-new')).thenAnswer(
          (_) async => JournalEntity.checklist(
            meta: testTask.meta.copyWith(id: 'checklist-new'),
            data: ChecklistData(
              title: 'Todos',
              linkedChecklistItems: const [],
              linkedTasks: [testTask.id],
            ),
          ),
        );
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailsPage(taskId: testTask.id),
            overrides: withServiceOverrides(hTaskDetailsPageOverrides()),
          ),
        );
        await tester.pumpAndSettle();
        expect(shown, findsNothing);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(TaskDetailsPage)),
        );
        await add(container);
        for (
          var i = 0;
          i < 10 &&
              container.read(taskFocusControllerProvider(testTask.id)) != null;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        // Not settled: the open checklist field's cursor keeps blinking. Two
        // pumps, as the field brings itself into view once it has the focus.
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));

        expect(
          container.read(taskFocusControllerProvider(testTask.id)),
          isNull,
        );
        expect(shown, findsOneWidget);
        expect(
          Scrollable.of(tester.element(shown)).position.pixels,
          greaterThan(0),
        );
        final row = tester.getRect(shown);
        expect(row.top, greaterThanOrEqualTo(0));
        expect(row.bottom, lessThan(300));
      });
    }

    testWidgets('suggestions focus intent scrolls to proposals section', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          TaskDetailsPage(taskId: testTask.id),
          overrides: [
            ...hTaskDetailsPageOverrides(),
            ...hTaskDetailsPageAgentOverrides(),
          ],
        ),
      );
      // Full settle: the page-load chain (async providers + entrance
      // animations) must finish before the focus intent is published.
      await tester.pumpAndSettle();

      expect(find.textContaining('Set estimate to 30 minutes'), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDetailsPage)),
      );
      container
          .read(taskFocusControllerProvider(testTask.id).notifier)
          .publishSuggestionFocus(alignment: 0.2);

      for (
        var i = 0;
        i < 10 &&
            container.read(taskFocusControllerProvider(testTask.id)) != null;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(
        container.read(taskFocusControllerProvider(testTask.id)),
        isNull,
      );
    });

    testWidgets(
      'suggestions focus clears when proposals section never mounts',
      (tester) async {
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            taskAgentProvider.overrideWith((ref, id) async => null),
          ]),
        );

        container
            .read(taskFocusControllerProvider(testTask.id).notifier)
            .publishSuggestionFocus();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidget2(
              TaskDetailsPage(taskId: testTask.id),
            ),
          ),
        );

        for (
          var i = 0;
          i < 10 &&
              container.read(taskFocusControllerProvider(testTask.id)) != null;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(
          container.read(taskFocusControllerProvider(testTask.id)),
          isNull,
        );

        container.dispose();
      },
    );
  });

  group('TaskDetailsPage Suggestions Anchor - ', () {
    setUpAll(() {
      registerTaskDetailsFallbacks();
      registerAllFallbackValues();
    });
    setUp(registerTaskDetailsServices);
    tearDown(getIt.reset);

    /// Four proposals, so the section is tall enough to scroll the rail well
    /// down the page — and long enough a sweep to observe.
    const fourItems = [
      ChangeItem(
        toolName: 'update_task_estimate',
        args: {'minutes': 30},
        humanSummary: 'Set estimate to 30 minutes',
      ),
      ChangeItem(
        toolName: 'add_checklist_item',
        args: {'title': 'Add a checklist item'},
        humanSummary: 'Add a checklist item',
      ),
      ChangeItem(
        toolName: 'set_task_language',
        args: {'languageCode': 'de', 'confidence': 'high'},
        humanSummary: 'Set language to "de"',
      ),
      ChangeItem(
        toolName: 'update_task_priority',
        args: {'priority': 'P1'},
        humanSummary: 'Raise priority to P1',
      ),
    ];

    /// Pumps the page with the AI card in view and the Confirm-all rail at
    /// the viewport's centre, far enough down the page that the correction
    /// has room to run: the collapse of the whole section has to fit above
    /// the scroll origin, or the clamp at zero would move the content below
    /// the card for a reason these tests are not about. A short viewport and
    /// a four-row section put the rail that far down.
    Future<ScrollPosition> pumpWithRailCentred(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      container
          .read(controllableOpenSuggestionCountProvider.notifier)
          .set(fourItems.length);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: makeTestableWidget2(
            TaskDetailsPage(taskId: testTask.id),
          ),
        ),
      );
      // Explicit pumps (not pumpAndSettle, which would hang on the AI
      // card's long-lived wake timers) to let the async providers resolve.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final confirmAll = find.text('Confirm all');
      expect(find.byType(ProposalsSection), findsOneWidget);
      expect(confirmAll, findsOneWidget);
      await Scrollable.ensureVisible(
        tester.element(confirmAll),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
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
      final sectionHeight = tester
          .getSize(find.byType(ProposalsSection, skipOffstage: false))
          .height;
      expect(
        position.pixels,
        greaterThan(sectionHeight + 20),
        reason:
            'the rail must sit further down the page than the section '
            'is tall, or the correction has no room',
      );
      return position;
    }

    testWidgets(
      'Accept all keeps everything below the AI card fixed while its rows '
      'collapse — the summary above slides down into the space they leave',
      (tester) async {
        final confirmationService = MockChangeSetConfirmationService();
        late final ProviderContainer container;
        when(() => confirmationService.confirmAll(any())).thenAnswer((_) async {
          container
              .read(controllableOpenSuggestionCountProvider.notifier)
              .set(0);
          return const [ToolExecutionResult(success: true, output: 'ok')];
        });

        container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableSuggestionOverrides(items: fourItems),
            changeSetConfirmationServiceProvider.overrideWith(
              (ref) => confirmationService,
            ),
          ]),
        );
        final position = await pumpWithRailCentred(tester, container);

        // The band directly under the card: the first thing the user is not
        // meant to see move. Offstage-tolerant, because the correction
        // decides where it ends up.
        final belowCard = find.byType(LinkedTasksWidget, skipOffstage: false);
        final proposals = find.byType(ProposalsSection, skipOffstage: false);
        final belowCardTop = tester.getTopLeft(belowCard).dy;
        final proposalsTop = tester.getTopLeft(proposals).dy;
        final offsetBefore = position.pixels;

        await tester.tap(find.text('Confirm all'));
        var proposalsDescended = false;
        for (var frame = 0; frame < 12; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
          expect(
            tester.getTopLeft(belowCard).dy,
            closeTo(belowCardTop, 1),
            reason:
                'the band below the card moved during Accept-all '
                'frame $frame',
          );
          if (proposals.evaluate().isNotEmpty &&
              tester.getTopLeft(proposals).dy > proposalsTop + 1) {
            proposalsDescended = true;
          }
        }

        // The rows really collapsed above the pinned edge: the section's top
        // came down to meet the rows still leaving, the offset gave back the
        // collapsed height, and the section is gone once the sweep settled.
        expect(proposalsDescended, isTrue);
        expect(position.pixels, lessThan(offsetBefore - 100));
        expect(proposals, findsNothing);

        verify(() => confirmationService.confirmAll(any())).called(1);
        expect(
          container.read(controllableOpenSuggestionCountProvider),
          isZero,
        );
        expect(tester.takeException(), isNull);
        container.dispose();
      },
    );

    testWidgets(
      'a header growing while the rows collapse composes with the same '
      'correction — the band below the card still does not move',
      (tester) async {
        // A title proposal lands in the header band while the sweep is still
        // running. The header reports its delta pre-paint like the card does,
        // so the two corrections sum and the pinned edge stays put.
        final updates = StreamController<Set<String>>.broadcast();
        addTearDown(updates.close);
        var currentTask = testTask;
        when(
          () => mockUpdateNotifications.updateStream,
        ).thenAnswer((_) => updates.stream);
        when(
          () => mockJournalDb.journalEntityById(testTask.meta.id),
        ).thenAnswer((_) async => currentTask);

        // The test releases the write itself, a few frames into the sweep,
        // so the title lands while rows are still collapsing.
        final release = Completer<void>();
        final confirmationService = MockChangeSetConfirmationService();
        late final ProviderContainer container;
        when(() => confirmationService.confirmAll(any())).thenAnswer((_) async {
          await release.future;
          currentTask = testTask.copyWith(
            data: testTask.data.copyWith(
              title: List.filled(
                6,
                'A title long enough to wrap onto several lines',
              ).join(' '),
            ),
          );
          updates.add({testTask.meta.id});
          container
              .read(controllableOpenSuggestionCountProvider.notifier)
              .set(0);
          return const [ToolExecutionResult(success: true, output: 'ok')];
        });

        container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableSuggestionOverrides(items: fourItems),
            changeSetConfirmationServiceProvider.overrideWith(
              (ref) => confirmationService,
            ),
          ]),
        );
        await pumpWithRailCentred(tester, container);

        final belowCard = find.byType(LinkedTasksWidget, skipOffstage: false);
        final header = find.byType(
          DesktopTaskHeaderConnector,
          skipOffstage: false,
        );
        final belowCardTop = tester.getTopLeft(belowCard).dy;
        final headerHeight = tester.getSize(header).height;

        await tester.tap(find.text('Confirm all'));
        for (var frame = 0; frame < 12; frame++) {
          if (frame == 2) release.complete();
          await tester.pump(const Duration(milliseconds: 100));
          expect(
            tester.getTopLeft(belowCard).dy,
            closeTo(belowCardTop, 1),
            reason: 'the band below the card moved on frame $frame',
          );
        }

        // The header really did grow — otherwise the assertion above would
        // hold trivially.
        expect(tester.getSize(header).height, greaterThan(headerHeight + 10));
        expect(tester.takeException(), isNull);
        container.dispose();
      },
    );

    testWidgets(
      'a new proposal (open count rises) while the card is visible does not '
      'jump the scroll',
      (tester) async {
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hControllableSuggestionOverrides(),
          ]),
        );
        // Start with a single open proposal so we can grow it mid-run.
        container.read(controllableOpenSuggestionCountProvider.notifier).set(1);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidget2(
              TaskDetailsPage(taskId: testTask.id),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.textContaining('Set estimate to 30 minutes'),
          findsOneWidget,
        );
        expect(find.byType(ProposalRow), findsOneWidget);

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
        final offsetBefore = position.pixels;

        // A new proposal lands (1 -> 2). The card is visible, so the growth
        // anchor must NOT engage — the card's own EnterTransition reveals the
        // growth in place rather than the page scrolling under the user.
        container.read(controllableOpenSuggestionCountProvider.notifier).set(2);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        expect(tester.takeException(), isNull);
        // The new proposal is shown (1 -> 2 rows) and the scroll position was
        // left untouched.
        expect(find.byType(ProposalRow), findsNWidgets(2));
        expect(position.pixels, offsetBefore);

        container.dispose();
      },
    );
  });

  group('TaskDetailsPage Off-screen Card Anchor - ', () {
    // Every accepted proposal collapses its row and shrinks the AI card. While
    // the card is visible that collapse is the reflow the user is watching;
    // once the card has scrolled above the viewport it instead drags the
    // linked entries the user *is* reading upwards. The proposals anchor is
    // structurally blind to it — a row collapsing inside the proposals section
    // does not move the section's top — so the card band reports its own
    // shrink and the below-card anchor replaces the proposals anchor.
    setUpAll(() {
      registerTaskDetailsFallbacks();
      registerAllFallbackValues();
    });
    setUp(
      () => registerTaskDetailsServices(
        // Enough below the card that it can scroll fully past the viewport top.
        linkedEntities: [
          for (var i = 0; i < 8; i++)
            testTextEntry.copyWith(
              meta: testTextEntry.meta.copyWith(id: 'linked-entry-$i'),
            ),
        ],
      ),
    );
    tearDown(getIt.reset);

    ScrollPosition scrollPositionOf(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    /// Pumps the page, scrolls until the AI card sits fully above the viewport
    /// top, and returns the scroll position. Fails loudly when the scenario
    /// cannot be reached, so the test can never silently assert nothing.
    Future<ScrollPosition> scrollCardOffScreen(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // These scenarios have the user reading the entries below the card, so
      // the history section must be open — it is also what gives the page
      // enough scroll extent to put the card past the viewport top. It is
      // expanded by default; scrolling its header into view builds the
      // entries below it, then the position returns to the top.
      await tester.scrollUntilVisible(
        find.text('History'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      scrollPositionOf(tester).jumpTo(0);
      await tester.pump();

      final position = scrollPositionOf(tester);
      final viewportTop = tester.getRect(find.byType(CustomScrollView)).top;
      // skipOffstage: false — a sliver scrolled past the viewport is offstage,
      // and the default finder would report it as absent rather than measuring
      // it. It is still laid out, which is exactly why its height changes still
      // move the content below it.
      final card = find.byType(AiSummaryCard, skipOffstage: false);
      // Past the top by more than the band's trailing padding: the page
      // measures the whole reported band (card plus its bottom padding), not
      // just the card, so clearing the card alone leaves the predicate false.
      position.jumpTo(
        position.pixels + (tester.getRect(card).bottom - viewportTop) + 40,
      );
      await tester.pump();

      expect(
        tester.getRect(card).bottom,
        lessThan(viewportTop),
        reason: 'the card never scrolled above the viewport top',
      );
      return position;
    }

    for (final scenario in [
      (
        // The pure card-collapse case: nothing above the card changes, so the
        // proposals anchor provably is not what keeps this stable.
        tool: 'set_task_language',
      ),
      (
        // A header delta and the card shrink compose into one correction.
        tool: 'update_task_estimate',
      ),
      (
        // Opposite-sign deltas: the checklist grows above while the card
        // shrinks below.
        tool: 'add_checklist_item',
      ),
    ]) {
      testWidgets(
        '${scenario.tool}: resolving with the card above the viewport keeps '
        'the below-card entries fixed',
        (tester) async {
          tester.view.physicalSize = const Size(800, 400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final confirmationService = MockChangeSetConfirmationService();
          late final ProviderContainer container;
          when(
            () => confirmationService.confirmItem(any(), any()),
          ).thenAnswer((_) async {
            container
                .read(controllableOpenSuggestionCountProvider.notifier)
                .set(0);
            return const ToolExecutionResult(success: true, output: 'ok');
          });

          container = ProviderContainer(
            overrides: withServiceOverrides([
              ...hTaskDetailsPageOverrides(),
              ...hLinkedEntriesOverrides(),
              ...hControllableSuggestionOverrides(
                items: hSingleSuggestion(scenario.tool),
              ),
              changeSetConfirmationServiceProvider.overrideWith(
                (ref) => confirmationService,
              ),
            ]),
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: makeTestableWidget2(TaskDetailsPage(taskId: testTask.id)),
            ),
          );

          // Confirm the row while the card is still visible, then scroll it
          // away before the collapse lands — the same shape as tapping and
          // scrolling on to read the entries below.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byType(ProposalRow), findsOneWidget);

          final position = await scrollCardOffScreen(tester);
          final entriesTop = tester
              .getTopLeft(find.byType(LinkedEntriesWithTimer))
              .dy;

          container
              .read(controllableOpenSuggestionCountProvider.notifier)
              .set(
                0,
              );
          for (var frame = 0; frame < 12; frame++) {
            await tester.pump(const Duration(milliseconds: 50));
            expect(
              tester.getTopLeft(find.byType(LinkedEntriesWithTimer)).dy,
              closeTo(entriesTop, 1),
              reason: 'below-card entries moved on frame $frame',
            );
          }

          expect(tester.takeException(), isNull);
          expect(position.pixels, isNot(isNaN));
          container.dispose();
        },
      );
    }

    testWidgets(
      'a new proposal arriving while the card is above the viewport keeps the '
      'below-card entries fixed',
      (tester) async {
        tester.view.physicalSize = const Size(800, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableSuggestionOverrides(),
          ]),
        );
        container.read(controllableOpenSuggestionCountProvider.notifier).set(1);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidget2(TaskDetailsPage(taskId: testTask.id)),
          ),
        );

        await scrollCardOffScreen(tester);
        final entriesTop = tester
            .getTopLeft(find.byType(LinkedEntriesWithTimer))
            .dy;

        // The growth-side dual: the card grows off-screen, so the visible
        // content below it must not be pushed down.
        container.read(controllableOpenSuggestionCountProvider.notifier).set(2);
        for (var frame = 0; frame < 8; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(
            tester.getTopLeft(find.byType(LinkedEntriesWithTimer)).dy,
            closeTo(entriesTop, 1),
            reason: 'below-card entries moved on frame $frame',
          );
        }

        expect(tester.takeException(), isNull);
        container.dispose();
      },
    );

    testWidgets(
      'a summary rewritten while the card is off-screen leaves the visible '
      'content where it is — no proposal changed, so the page armed nothing',
      (tester) async {
        tester.view.physicalSize = const Size(800, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        var tldr = 'Short.';
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableSuggestionOverrides(
              report: () => makeTestReport(tldr: tldr),
            ),
          ]),
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidget2(TaskDetailsPage(taskId: testTask.id)),
          ),
        );

        await scrollCardOffScreen(tester);
        final card = find.byType(AiSummaryCard, skipOffstage: false);
        final cardHeight = tester.getSize(card).height;
        final entriesTop = tester
            .getTopLeft(find.byType(LinkedEntriesWithTimer))
            .dy;

        // An agent wake rewrites the summary; the proposals are untouched.
        tldr = List.filled(30, 'The summary now says a good deal more.').join(
          ' ',
        );
        container.invalidate(agentReportProvider);
        for (var frame = 0; frame < 8; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(
            tester.getTopLeft(find.byType(LinkedEntriesWithTimer)).dy,
            closeTo(entriesTop, 1),
            reason: 'below-card entries moved on frame $frame',
          );
        }

        // The card really did grow, out of sight.
        expect(tester.getSize(card).height, greaterThan(cardHeight + 50));
        expect(tester.takeException(), isNull);
        container.dispose();
      },
    );

    testWidgets('opens in one step: the bands wait for the AI card', (
      tester,
    ) async {
      final report = Completer<AgentReportEntity?>();
      await tester.pumpWidget(
        makeTestableWidget2(
          TaskDetailsPage(taskId: testTask.id),
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableSuggestionOverrides(report: () => report.future),
          ]),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(EmptyScaffoldWithTitle), findsOneWidget);
      expect(find.byType(TaskForm), findsNothing);

      report.complete(makeTestReport());
      await tester.pump();
      await tester.pump();
      expect(find.byType(EmptyScaffoldWithTitle), findsNothing);
      expect(find.byType(TaskForm), findsOneWidget);
      expect(find.byType(AiSummaryCard), findsOneWidget);
      // The bands' entrance runs out.
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a user scroll during the resolve window releases the hold', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final container = ProviderContainer(
        overrides: withServiceOverrides([
          ...hTaskDetailsPageOverrides(),
          ...hLinkedEntriesOverrides(),
          ...hControllableSuggestionOverrides(),
        ]),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: makeTestableWidget2(TaskDetailsPage(taskId: testTask.id)),
        ),
      );

      await scrollCardOffScreen(tester);

      // Arm the hold, then scroll deliberately: stabilization must never fight
      // input, however long its window still had to run.
      container.read(controllableOpenSuggestionCountProvider.notifier).set(1);
      await tester.pump();
      final entriesTopBefore = tester
          .getTopLeft(find.byType(LinkedEntriesWithTimer))
          .dy;

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -120),
      );
      await tester.pump();

      // The content follows the finger. The offset itself is no measure of
      // that: the card is still collapsing out of sight above, and that
      // shrink is taken out of the offset so it cannot move the page.
      expect(
        tester.getTopLeft(find.byType(LinkedEntriesWithTimer)).dy,
        closeTo(entriesTopBefore - 120, 1),
      );
      expect(tester.takeException(), isNull);
      container.dispose();
    });

    testWidgets(
      'a linked task appearing long after the resolve window leaves the '
      'proposals and the offset untouched',
      (tester) async {
        // `create_follow_up_task` links its new task only after awaiting agent
        // content generation, so the linked-tasks band can grow seconds after
        // the tap. The band sits BELOW the proposals now: its growth is the
        // visible reflow underneath them, so the armed hold must ignore the
        // delta — the proposals stay put because nothing above them moved,
        // not because the offset was corrected.
        tester.view.physicalSize = const Size(800, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableLinkedTasksOverrides(),
            ...hControllableSuggestionOverrides(),
          ]),
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidget2(TaskDetailsPage(taskId: testTask.id)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        final proposals = find.byType(ProposalsSection);
        expect(proposals, findsOneWidget);
        final position = scrollPositionOf(tester);
        await tester.ensureVisible(proposals);
        await tester.pump();

        // Well past _suggestionResolveHold, so nothing armed earlier can be
        // what keeps this stable.
        await tester.pump(const Duration(seconds: 2));
        final proposalsTop = tester.getTopLeft(proposals).dy;
        final offsetBefore = position.pixels;
        final bandHeightBefore = tester
            .getSize(find.byType(LinkedTasksWidget, skipOffstage: false))
            .height;

        container.read(controllableLinkedTaskCountProvider.notifier).set(1);
        for (var frame = 0; frame < 6; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(
            tester.getTopLeft(proposals).dy,
            closeTo(proposalsTop, 1),
            reason: 'proposals moved on frame $frame',
          );
        }

        // The band really did change height below the proposals — otherwise
        // the assertion above would hold trivially.
        expect(
          tester
              .getSize(find.byType(LinkedTasksWidget, skipOffstage: false))
              .height,
          isNot(closeTo(bandHeightBefore, 1)),
        );
        // And the offset was left alone: nothing above the proposals moved.
        expect(position.pixels, closeTo(offsetBefore, 1));
        expect(tester.takeException(), isNull);
        container.dispose();
      },
    );

    testWidgets(
      'a link changing relationship type resizes the band without moving the '
      'proposals or the offset, even though the count is unchanged',
      (tester) async {
        // TaskLinkGroupsController re-emits whenever the resolved entries
        // differ, not only when links are added or removed. totalCount is
        // flat + typed, so a link moving between those buckets — a synced
        // link-type change — resizes the band (each relation has a heading of
        // its own) while the count stays identical. The band sits
        // below the proposals, so that resize must reflow underneath them
        // with no offset correction.
        tester.view.physicalSize = const Size(800, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableLinkedTasksOverrides(),
            ...hControllableSuggestionOverrides(),
          ]),
        );
        container.read(controllableLinkedTaskCountProvider.notifier).set(2);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidget2(TaskDetailsPage(taskId: testTask.id)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        final proposals = find.byType(ProposalsSection);
        expect(proposals, findsOneWidget);
        final position = scrollPositionOf(tester);
        await tester.ensureVisible(proposals);
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));

        final proposalsTop = tester.getTopLeft(proposals).dy;
        final offsetBefore = position.pixels;
        final bandHeightBefore = tester
            .getSize(find.byType(LinkedTasksWidget, skipOffstage: false))
            .height;

        container.read(controllableLinkedTaskTypedProvider.notifier).set(true);
        for (var frame = 0; frame < 6; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(
            tester.getTopLeft(proposals).dy,
            closeTo(proposalsTop, 1),
            reason: 'proposals moved on frame $frame',
          );
        }

        // The type change really did resize the band — otherwise the
        // assertion above would hold trivially.
        expect(
          tester
              .getSize(find.byType(LinkedTasksWidget, skipOffstage: false))
              .height,
          isNot(closeTo(bandHeightBefore, 1)),
        );
        // And the offset was left alone: nothing above the proposals moved.
        expect(position.pixels, closeTo(offsetBefore, 1));
        expect(tester.takeException(), isNull);
        container.dispose();
      },
    );

    testWidgets(
      'the first link change after mounting onto an already-resolved provider '
      'still reflows only below the proposals',
      (tester) async {
        // taskLinkGroupsControllerProvider is cached for entryCacheDuration, so
        // a page can mount onto an AsyncData provider and get no emission for
        // the value already there. Without seeding the baseline from the
        // listener's own previous value, the first real change would only
        // establish the baseline and arm nothing.
        tester.view.physicalSize = const Size(800, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableLinkedTasksOverrides(),
            ...hControllableSuggestionOverrides(),
          ]),
        );
        container.read(controllableLinkedTaskCountProvider.notifier).set(1);

        // Warm the provider to AsyncData *before* the page mounts, and keep the
        // subscription alive so it is not auto-disposed in between.
        final warmup = container.listen(
          taskLinkGroupsControllerProvider(testTask.meta.id),
          (_, _) {},
        );
        await container.read(
          taskLinkGroupsControllerProvider(testTask.meta.id).future,
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidget2(TaskDetailsPage(taskId: testTask.id)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        final proposals = find.byType(ProposalsSection);
        expect(proposals, findsOneWidget);
        final position = scrollPositionOf(tester);
        await tester.ensureVisible(proposals);
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));

        final proposalsTop = tester.getTopLeft(proposals).dy;
        final offsetBefore = position.pixels;
        final bandHeightBefore = tester
            .getSize(find.byType(LinkedTasksWidget, skipOffstage: false))
            .height;

        // The very first change this page ever sees for the provider, pushed as
        // a single AsyncData the way the real controller's update-stream
        // listener does — no AsyncLoading in between to seed the baseline.
        (container.read(
          taskLinkGroupsControllerProvider(testTask.meta.id).notifier,
        ) as ControllableTaskLinkGroupsController).push(hLinkGroups(count: 2));
        for (var frame = 0; frame < 6; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(
            tester.getTopLeft(proposals).dy,
            closeTo(proposalsTop, 1),
            reason: 'proposals moved on frame $frame',
          );
        }

        // The band really did resize below the proposals, and the offset was
        // left alone: nothing above them moved.
        expect(
          tester
              .getSize(find.byType(LinkedTasksWidget, skipOffstage: false))
              .height,
          isNot(closeTo(bandHeightBefore, 1)),
        );
        expect(position.pixels, closeTo(offsetBefore, 1));
        expect(tester.takeException(), isNull);
        warmup.close();
        container.dispose();
      },
    );

    testWidgets(
      'a linked task appearing below the viewport leaves the content the user '
      'is reading alone',
      (tester) async {
        // The linked-tasks listener fires without the user having touched
        // anything — a sync can change the link set at any scroll position.
        // Down there the growth moves nothing on screen, so compensating it
        // would drag the header and checklist upwards for no reason.
        //
        // Short viewport so the band is genuinely past the fold at offset 0;
        // the width is unchanged, so the layout above it is identical.
        tester.view.physicalSize = const Size(800, 200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final container = ProviderContainer(
          overrides: withServiceOverrides([
            ...hTaskDetailsPageOverrides(),
            ...hLinkedEntriesOverrides(),
            ...hControllableLinkedTasksOverrides(),
            ...hControllableSuggestionOverrides(),
          ]),
        );

        // Start populated and then *grow* the band. A shrink at offset zero is
        // clamped by minScrollExtent and would pass whether or not the gate
        // exists; growth is what actually pushes the offset forward.
        container.read(controllableLinkedTaskCountProvider.notifier).set(1);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidget2(TaskDetailsPage(taskId: testTask.id)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        // The bands have risen into place.
        await tester.pump(const Duration(milliseconds: 300));

        // Stay at the top, where the header is what the user is reading and
        // the linked-tasks band is far below the fold.
        final position = scrollPositionOf(tester);
        expect(position.pixels, isZero);
        final viewportBottom = tester
            .getRect(find.byType(CustomScrollView))
            .bottom;
        expect(
          tester
              .getTopLeft(find.byType(LinkedTasksWidget, skipOffstage: false))
              .dy,
          greaterThanOrEqualTo(viewportBottom),
          reason: 'the linked-tasks band was not below the viewport',
        );

        final header = find.byType(DesktopTaskHeaderConnector);
        final headerTop = tester.getTopLeft(header).dy;

        container.read(controllableLinkedTaskCountProvider.notifier).set(2);
        for (var frame = 0; frame < 6; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(
            tester.getTopLeft(header).dy,
            closeTo(headerTop, 1),
            reason: 'the header moved on frame $frame',
          );
        }

        expect(position.pixels, isZero);
        expect(tester.takeException(), isNull);
        container.dispose();
      },
    );
  });
}
