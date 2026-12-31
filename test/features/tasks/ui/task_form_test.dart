import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/features/github/ui/task_pull_requests_section.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/tasks/state/linked_task_draft_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklists_widget.dart';
import 'package:lotti/features/tasks/ui/header/desktop_task_header_connector.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_tasks_widget.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/task_preview_modal.dart';
import 'package:lotti/features/tasks/ui/task_form.dart';
import 'package:lotti/features/tasks/ui/widgets/task_first_run_actions.dart';
import 'package:lotti/features/tasks/ui/widgets/task_page_guide.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fake_linked_entries_controller.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../test_helper.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_utils.dart';
import '../../github/linked_pull_request_overrides.dart';

class _TestEntryController extends EntryController {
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

class _NullEntryController extends EntryController {
  @override
  Future<EntryState?> build() async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestGetItMocks mocks;

  setUpAll(() {
    registerFallbackValue(fallbackJournalEntity);
    registerFallbackValue(FakeTaskData());
  });

  setUp(() async {
    mocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
          ..registerSingleton<EditorStateService>(MockEditorStateService())
          ..registerSingleton<TimeService>(TimeService());

        final mockEntitiesCacheService = MockEntitiesCacheService();
        when(() => mockEntitiesCacheService.sortedCategories).thenReturn([]);
        when(() => mockEntitiesCacheService.sortedLabels).thenReturn([]);
        when(
          () => mockEntitiesCacheService.getLabelById(any()),
        ).thenReturn(null);
        getIt.registerSingleton<EntitiesCacheService>(mockEntitiesCacheService);
      },
    );

    when(
      () => mocks.journalDb.getLinkedEntities(any()),
    ).thenAnswer((_) async => <JournalEntity>[]);
    when(
      mocks.journalDb.watchConfigFlags,
    ).thenAnswer((_) => const Stream<Set<ConfigFlag>>.empty());
  });

  tearDown(tearDownTestGetIt);

  Widget buildSubject({
    required Task task,
    AgentDomainEntity? agent,
    AgentDomainEntity? report,
    GlobalKey? cardRegionKey,
    List<EntryLink>? linkedEntries,
    List<JournalEntity> linkedTargets = const [],
    GlobalKey? pullRequestsFocusKey,
    bool hasPullRequest = false,
    List<TaskDocumentEntry> documents = const [],
    GlobalKey? documentsFocusKey,
    bool documentsEnabled = true,
  }) {
    return RiverpodWidgetTestBench(
      overrides: [
        taskDocumentsEnabledProvider.overrideWithValue(documentsEnabled),
        if (hasPullRequest) ...linkedPullRequestOverrides(task.meta.id),
        taskDocumentsProvider(task.meta.id).overrideWith((ref) => documents),
        entryControllerProvider(task.meta.id).overrideWith(
          () => _TestEntryController(task),
        ),
        // The real controller reads links through `JournalDb.linksFromId`, a
        // Drift selectable no mock here answers — it would land in AsyncError,
        // and `watchTaskIsFirstRun` reads an unresolved provider as *unknown*,
        // so nothing first-run would ever render.
        linkedEntriesControllerProvider(task.meta.id).overrideWith(
          () => FakeLinkedEntriesController(links: linkedEntries ?? const []),
        ),
        // `watchTaskIsFirstRun` only trusts "no linked note" once every link
        // has resolved to an entity, so a link needs its target on hand.
        for (final target in linkedTargets)
          entryControllerProvider(target.meta.id).overrideWith(
            () => _TestEntryController(target),
          ),
        taskAgentProvider.overrideWith(
          (ref, id) async => agent,
        ),
        agentReportProvider.overrideWith(
          (ref, agentId) async => report,
        ),
        templateForAgentProvider.overrideWith(
          (ref, agentId) async => null,
        ),
        agentIsRunningProvider.overrideWith(
          (ref, agentId) => Stream.value(false),
        ),
        agentStateProvider.overrideWith(
          (ref, agentId) async => null,
        ),
      ],
      child: SingleChildScrollView(
        child: TaskForm(
          taskId: task.meta.id,
          cardRegionKey: cardRegionKey,
          pullRequestsFocusKey: pullRequestsFocusKey,
          documentsFocusKey: documentsFocusKey,
        ),
      ),
    );
  }

  /// The reporter wrapping [of], or fails the lookup if the band is unreported.
  ViewportStableSizeReporter reporterFor(
    WidgetTester tester,
    Finder of,
  ) {
    return tester.widget<ViewportStableSizeReporter>(
      find
          .ancestor(of: of, matching: find.byType(ViewportStableSizeReporter))
          .first,
    );
  }

  group('TaskForm — guide band', () {
    const guideKey = ValueKey<String>('a-guide');

    TaskPageGuideController guides(WidgetTester tester) =>
        ProviderScope.containerOf(
          tester.element(find.byType(TaskForm)),
        ).read(taskPageGuideProvider.notifier);

    Widget guide(BuildContext _) => const SizedBox(key: guideKey, height: 40);

    /// Lets a band's change land and its scroll hold run out: the hold is
    /// released by a timer, which settling alone does not wait for.
    Future<void> settleBand(WidgetTester tester) async {
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('a page nobody guides has no guide band', (tester) async {
      await tester.pumpWidget(buildSubject(task: testTask));
      await tester.pumpAndSettle();

      // The band stays to report the next guide, and takes no room.
      expect(
        tester
            .getSize(
              find.byKey(ValueKey('guide-size-reporter-${testTask.meta.id}')),
            )
            .height,
        0,
      );
      expect(find.byKey(guideKey), findsNothing);
    });

    testWidgets("draws its task's guide between the header and the task's "
        'content, in a band that reports its size', (tester) async {
      await tester.pumpWidget(buildSubject(task: testTask));
      await tester.pumpAndSettle();

      guides(tester).show(taskId: testTask.meta.id, builder: guide);
      await settleBand(tester);

      expect(find.byKey(guideKey), findsOneWidget);
      // Reported like the header, so a guide growing or leaving animates
      // the page instead of jumping it.
      expect(
        reporterFor(tester, find.byKey(guideKey)).key,
        ValueKey('guide-size-reporter-${testTask.meta.id}'),
      );
      final guideRect = tester.getRect(find.byKey(guideKey));
      expect(
        guideRect.top,
        greaterThan(
          tester.getRect(find.byType(DesktopTaskHeaderConnector)).bottom,
        ),
      );
      expect(
        guideRect.bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(AiSummaryCard)).top),
      );
      // The task's own content is all still there.
      expect(find.byType(AiSummaryCard), findsOneWidget);
      expect(find.byType(ChecklistsWidget), findsOneWidget);
    });

    testWidgets("a guide standing on another task is not this page's", (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(task: testTask));
      await tester.pumpAndSettle();

      guides(tester).show(taskId: 'another-task', builder: guide);
      await settleBand(tester);

      expect(find.byKey(guideKey), findsNothing);
    });

    testWidgets('the band leaves with its guide', (tester) async {
      await tester.pumpWidget(buildSubject(task: testTask));
      await tester.pumpAndSettle();
      guides(tester).show(taskId: testTask.meta.id, builder: guide);
      await settleBand(tester);
      final cardTop = tester.getRect(find.byType(AiSummaryCard)).top;

      guides(tester).dismiss(testTask.meta.id);
      await settleBand(tester);

      expect(find.byKey(guideKey), findsNothing);
      // The band stays to report the next guide, and takes no room.
      expect(
        tester
            .getSize(
              find.byKey(ValueKey('guide-size-reporter-${testTask.meta.id}')),
            )
            .height,
        0,
      );
      // The content moves up into the room the guide leaves.
      expect(
        tester.getRect(find.byType(AiSummaryCard)).top,
        lessThan(cardTop),
      );
    });
  });

  group('TaskForm — first-run block', () {
    testWidgets(
      'a task with nothing on it gets the first-run block, and the AI card '
      'stands its assign CTA down so the offer is not made twice',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );

        await tester.pumpWidget(buildSubject(task: blank));
        await tester.pumpAndSettle();

        expect(find.byType(TaskFirstRunActions), findsOneWidget);
        expect(find.byType(AssignAgentCta), findsNothing);
        expect(find.byType(TaskDocumentsSection), findsNothing);
      },
    );

    testWidgets(
      'the block retires as soon as the task holds a checklist',
      (tester) async {
        // Blank in every other respect, so the checklist is the only thing
        // that can be retiring the block.
        final withContent = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const ['c1']),
          entryText: null,
        );

        await tester.pumpWidget(buildSubject(task: withContent));
        await tester.pumpAndSettle();

        expect(find.byType(TaskFirstRunActions), findsNothing);
      },
    );

    testWidgets(
      'a linked entry retires it — that is where "Write a note" lands, so '
      'without this rule the block kept offering a row already used',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );

        await tester.pumpWidget(
          buildSubject(
            task: blank,
            linkedEntries: [
              EntryLink.basic(
                id: 'link-1',
                fromId: blank.meta.id,
                toId: testTextEntry.meta.id,
                createdAt: DateTime(2026, 8, 4),
                updatedAt: DateTime(2026, 8, 4),
                vectorClock: null,
              ),
            ],
            linkedTargets: [testTextEntry],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TaskFirstRunActions), findsNothing);
      },
    );

    testWidgets(
      'a linked TASK does not retire it — that relationship has its own card, '
      'and counting it made the block depend on which end of the link you '
      'were standing on',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );
        final other = testTask.copyWith(
          meta: testTask.meta.copyWith(id: 'other-task'),
        );

        await tester.pumpWidget(
          buildSubject(
            task: blank,
            linkedEntries: [
              EntryLink.basic(
                id: 'link-task',
                fromId: blank.meta.id,
                toId: other.meta.id,
                createdAt: DateTime(2026, 8, 4),
                updatedAt: DateTime(2026, 8, 4),
                vectorClock: null,
              ),
            ],
            linkedTargets: [other],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TaskFirstRunActions), findsOneWidget);
      },
    );

    testWidgets(
      'an attached agent retires it too — the task is already doing something',
      (tester) async {
        final blank = testTask.copyWith(
          data: testTask.data.copyWith(title: '', checklistIds: const []),
          entryText: null,
        );

        await tester.pumpWidget(
          buildSubject(task: blank, agent: makeTestIdentity()),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TaskFirstRunActions), findsNothing);
      },
    );
  });

  group('TaskForm', () {
    testWidgets('renders nothing when entry is null', (tester) async {
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          overrides: [
            entryControllerProvider('no-entry').overrideWith(
              _NullEntryController.new,
            ),
          ],
          child: const TaskForm(taskId: 'no-entry'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DesktopTaskHeaderConnector), findsNothing);
    });

    testWidgets('renders core child widgets for a task', (tester) async {
      await tester.pumpWidget(buildSubject(task: testTask));
      await tester.pumpAndSettle();

      expect(find.byType(DesktopTaskHeaderConnector), findsOneWidget);
      // The new unified AI surface replaces the prior AgentSuggestionsPanel
      // + TaskAgentReportSection split, so the form embeds a single card.
      expect(find.byType(AiSummaryCard), findsOneWidget);
      expect(find.byType(LinkedTasksWidget), findsOneWidget);
      expect(find.byType(ChecklistsWidget), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(ChecklistsWidget),
          matching: find.byType(ViewportStableSizeReporter),
        ),
        findsOneWidget,
      );
      // The header is reported too: confirmed proposals (labels, due date,
      // priority, status, title) grow it above the AI card, and unreported
      // growth there would displace the proposals mid-confirm.
      expect(
        find.ancestor(
          of: find.byType(DesktopTaskHeaderConnector),
          matching: find.byType(ViewportStableSizeReporter),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'reports the linked-tasks band, which a confirmed follow-up task '
      'resizes above the AI card',
      (tester) async {
        await tester.pumpWidget(buildSubject(task: testTask));
        await tester.pumpAndSettle();

        expect(
          find.ancestor(
            of: find.byType(LinkedTasksWidget),
            matching: find.byType(ViewportStableSizeReporter),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'reports the header and the AI card unconditionally, and the work bands '
      'below the card only while the below-card hold is armed',
      (tester) async {
        await tester.pumpWidget(buildSubject(task: testTask));
        await tester.pumpAndSettle();

        // Whichever edge the page pins — the card's bottom while it is
        // visible, the seam below the work bands once it has scrolled away —
        // lies below both the header and the card, so their height changes
        // are compensated unconditionally: a proposal row collapsing inside
        // the card must never move what sits under that edge.
        for (final band in [
          find.byType(DesktopTaskHeaderConnector),
          find.byType(AiSummaryCard),
        ]) {
          expect(reporterFor(tester, band).offscreenOnly, isFalse);
        }
        // The checklist and linked-tasks bands sit BELOW the card, so while
        // the card is visible their growth is the visible reflow under its
        // pinned edge — compensating it would drag the proposals out from
        // under the user's pointer.
        for (final band in [
          find.byType(ChecklistsWidget),
          find.byType(LinkedTasksWidget),
        ]) {
          expect(reporterFor(tester, band).offscreenOnly, isTrue);
        }
      },
    );

    testWidgets(
      'gives every reported band a distinct task-scoped key, with and without '
      'the legacy body band',
      (tester) async {
        // StaggeredEntrance maps children through flutter_animate, which drops
        // their keys, so the Column matches children positionally. Toggling the
        // body band shifts every band below it by one slot; without distinct
        // keys a reporter's measured height baseline would be reused for a
        // different band and emit a bogus delta on the next layout.
        for (final task in [
          testTask,
          testTask.copyWith(
            entryText: const EntryText(plainText: 'legacy body text'),
          ),
        ]) {
          await tester.pumpWidget(buildSubject(task: task));
          await tester.pumpAndSettle();

          final keys = tester
              .widgetList<ViewportStableSizeReporter>(
                find.byType(ViewportStableSizeReporter),
              )
              .map((reporter) => reporter.key)
              .toList();

          // The AI card leads the page right below the identity header so a
          // reader lands on "what is this task about" before the work
          // sections. The guide and pull-request bands are there on a task
          // that has none, so that they can report their arrival.
          expect(keys.toSet(), hasLength(keys.length));
          expect(
            keys.map((key) => (key! as ValueKey<String>).value).toList(),
            [
              'header-size-reporter-${task.meta.id}',
              'guide-size-reporter-${task.meta.id}',
              'ai-card-size-reporter-${task.meta.id}',
              'checklist-size-reporter-${task.meta.id}',
              'linked-tasks-size-reporter-${task.meta.id}',
              'pull-requests-size-reporter-${task.meta.id}',
              'documents-size-reporter-${task.meta.id}',
            ],
          );
          for (final band in ['guide', 'pull-requests']) {
            expect(
              tester
                  .getSize(
                    find.byKey(ValueKey('$band-size-reporter-${task.meta.id}')),
                  )
                  .height,
              0,
              reason: '$band takes no room on a task without one',
            );
          }
        }
      },
    );

    testWidgets(
      'adds the pull requests band, after linked tasks, with its own key and '
      'marked by pullRequestsFocusKey, while one is linked: tracking them '
      'alone adds none',
      (tester) async {
        final tracking = testTask.copyWith(
          data: testTask.data.copyWith(tracksPullRequests: true),
        );
        final focusKey = GlobalKey(debugLabel: 'pull-requests');
        await tester.pumpWidget(
          buildSubject(task: tracking, pullRequestsFocusKey: focusKey),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TaskPullRequestsSection), findsNothing);

        // A fresh scope: overrides are read once, when a scope mounts.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          buildSubject(
            task: tracking,
            hasPullRequest: true,
            pullRequestsFocusKey: focusKey,
          ),
        );
        await tester.pumpAndSettle();

        final keys = tester
            .widgetList<ViewportStableSizeReporter>(
              find.byType(ViewportStableSizeReporter),
            )
            .map((reporter) => (reporter.key! as ValueKey<String>).value)
            .toList();
        expect(keys.skip(keys.length - 3), [
          'linked-tasks-size-reporter-${testTask.meta.id}',
          'pull-requests-size-reporter-${testTask.meta.id}',
          'documents-size-reporter-${testTask.meta.id}',
        ]);
        expect(
          reporterFor(
            tester,
            find.byType(TaskPullRequestsSection),
          ).offscreenOnly,
          isTrue,
        );
        // The page scrolls to this key once the first one is linked.
        expect(
          find.descendant(
            of: find.byKey(focusKey),
            matching: find.byType(TaskPullRequestsSection),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a task with documents gets the Documents band last, below pull '
      'requests, reported off-screen and marked for the focus scroll; a task '
      'without one gets it too, to start the first',
      (tester) async {
        final focusKey = GlobalKey(debugLabel: 'documents');
        await tester.pumpWidget(
          buildSubject(
            task: testTask,
            hasPullRequest: true,
            documents: [
              taskDocumentEntry(clock: {'a': 1}),
            ],
            documentsFocusKey: focusKey,
          ),
        );
        await tester.pumpAndSettle();

        final keys = tester
            .widgetList<ViewportStableSizeReporter>(
              find.byType(ViewportStableSizeReporter),
            )
            .map((reporter) => (reporter.key! as ValueKey<String>).value)
            .toList();
        expect(keys.last, 'documents-size-reporter-${testTask.meta.id}');
        expect(
          keys[keys.length - 2],
          'pull-requests-size-reporter-${testTask.meta.id}',
        );
        expect(
          reporterFor(tester, find.byType(TaskDocumentsSection)).offscreenOnly,
          isTrue,
        );
        expect(
          find.descendant(
            of: find.byKey(focusKey),
            matching: find.byType(TaskDocumentsSection),
          ),
          findsOneWidget,
        );

        // A fresh scope: overrides are read once, when a scope mounts.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(buildSubject(task: testTask));
        await tester.pumpAndSettle();
        expect(find.byKey(TaskDocumentsSectionKeys.add), findsOneWidget);
        expect(find.byKey(TaskDocumentsSectionKeys.empty), findsOneWidget);
      },
    );

    testWidgets(
      'the cards below the AI card stand the same distance apart, an empty '
      'linked task among them',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            task: testTask,
            hasPullRequest: true,
            documents: [
              taskDocumentEntry(clock: {'a': 1}),
            ],
          ),
        );
        await tester.pumpAndSettle();
        ProviderScope.containerOf(tester.element(find.byType(TaskForm)))
            .read(linkedTaskDraftProvider(testTask.meta.id).notifier)
            .add();
        await tester.pumpAndSettle();

        Rect card(Type section) => tester.getRect(
          find.descendant(
            of: find.byType(section),
            matching: find.byType(DesignSystemSectionCard),
          ),
        );
        final linked = card(LinkedTasksWidget);
        final pullRequests = card(TaskPullRequestsSection);
        final documents = card(TaskDocumentsSection);
        expect(
          documents.top - pullRequests.bottom,
          pullRequests.top - linked.bottom,
        );
      },
    );

    testWidgets(
      'a task with documents gets no Documents band while task documents '
      'are switched off',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            task: testTask,
            documents: [
              taskDocumentEntry(clock: {'a': 1}),
            ],
            documentsEnabled: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TaskDocumentsSection), findsNothing);
      },
    );

    testWidgets('a task the AI card names opens as a preview of that task', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(task: testTask));
      await tester.pumpAndSettle();

      tester
          .widget<AiSummaryCard>(find.byType(AiSummaryCard))
          .onOpenLinkedTask!('linked-task');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        tester
            .widget<TaskPreviewContent>(find.byType(TaskPreviewContent))
            .taskId,
        'linked-task',
      );
    });

    testWidgets('exposes the AI card band through cardRegionKey', (
      tester,
    ) async {
      // The page measures this box, not the seam below the card: the seam sits
      // a further step5 + step5 lower, and in that gap the card is already out
      // of sight while the seam is not — so a predicate measured there would
      // disagree with the band that reports under it.
      final cardRegionKey = GlobalKey(debugLabel: 'card-region');
      await tester.pumpWidget(
        buildSubject(task: testTask, cardRegionKey: cardRegionKey),
      );
      await tester.pumpAndSettle();

      expect(cardRegionKey.currentContext, isNotNull);
      final band =
          cardRegionKey.currentContext!.findRenderObject()! as RenderBox;
      final reporter = find
          .ancestor(
            of: find.byType(AiSummaryCard),
            matching: find.byType(ViewportStableSizeReporter),
          )
          .first;
      expect(
        band.localToGlobal(Offset(0, band.size.height)).dy,
        closeTo(tester.getRect(reporter).bottom, 0.1),
      );
    });

    testWidgets('agent report shows content when agent has report', (
      tester,
    ) async {
      final agent = makeTestIdentity(
        id: 'agent-for-task',
        agentId: 'agent-for-task',
      );
      final report = makeTestReport(
        agentId: 'agent-for-task',
        content:
            '## 📋 TLDR\nTask is going well.\n\n'
            '## ✅ Achieved\n- Done things\n',
      );

      await tester.pumpWidget(
        buildSubject(task: testTask, agent: agent, report: report),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('TLDR'), findsOneWidget);
      expect(find.textContaining('Task is going well'), findsOneWidget);
    });

    testWidgets('agent report section hidden when no agent exists', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(task: testTask));
      await tester.pumpAndSettle();

      // AiSummaryCard is in the tree; with no agent attached it surfaces
      // the "Assign Agent" CTA and no TLDR copy.
      expect(find.byType(AiSummaryCard), findsOneWidget);
      expect(find.textContaining('TLDR'), findsNothing);
    });
  });
}
