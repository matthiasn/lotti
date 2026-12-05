import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/features/agents/service/project_recommendation_service.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_inline_action.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/projects/state/project_detail_record_provider.dart';
import 'package:lotti/features/projects/ui/widgets/project_recommendations_panel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/screenshot_harness.dart' show loadAppFonts;
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/change_set_factories.dart';

void main() {
  // These tests compare positions that depend on text width: pin the bundled
  // fonts so they read the same whichever suite ran first (test/README.md,
  // "Committed per-feature harnesses").
  setUpAll(loadAppFonts);
  const projectId = 'project-1';
  final now = DateTime(2026, 9, 5, 12);
  final runCreatedAt = now.subtract(const Duration(hours: 2));
  late MockProjectRecommendationService service;
  late MockProjectProposalService proposalService;
  late int pendingReads;

  setUpAll(registerAllFallbackValues);
  setUp(() {
    service = MockProjectRecommendationService();
    proposalService = MockProjectProposalService();
    when(() => proposalService.canUndo(any(), any())).thenReturn(true);
    pendingReads = 0;
  });

  ProjectRecommendationEntity step(
    String id,
    String title, {
    int position = 0,
    ProjectRecommendationStatus status = ProjectRecommendationStatus.active,
    String? createdTaskId,
  }) => makeTestProjectRecommendation(
    id: id,
    agentId: 'agent-1',
    projectId: projectId,
    title: title,
    position: position,
    status: status,
    createdTaskId: createdTaskId,
    rationale: null,
    priority: null,
    createdAt: runCreatedAt,
  );

  final steps = [
    step('s1', 'Confirm the escort'),
    step('s2', 'Split the first wave', position: 1),
    step('s3', 'Brief the elders', position: 2),
    step('s4', 'Stage the krill', position: 3),
    step('s5', 'Tag the pathfinders', position: 4),
  ];

  /// A change to the project itself: it waits under "Needs your OK".
  final proposals = makeTestChangeSet(
    id: 'set-1',
    agentId: 'agent-1',
    taskId: projectId,
    items: const [
      ChangeItem(
        toolName: 'update_project_status',
        args: {'status': 'monitoring'},
        humanSummary: 'Set status',
      ),
    ],
  );
  const statusSentence = 'Update project status to Monitoring';

  /// A task the agent wants to create: it joins "Up next".
  final taskProposals = makeTestChangeSet(
    id: 'set-tasks',
    agentId: 'agent-1',
    taskId: projectId,
    items: const [
      ChangeItem(
        toolName: 'create_task',
        args: {'title': 'Pack fish'},
        humanSummary: 'Create task',
      ),
    ],
  );

  Widget subject({
    List<ProjectRecommendationEntity>? items,
    DateTime? run,
    List<AgentDomainEntity> sets = const [],
    bool enabled = true,
    ValueChanged<String>? onOpenTask,
    ValueChanged<String>? onTaskCreated,
    double width = 390,
    bool withoutSnapshot = false,
    bool legacyRun = false,
    ProjectStatus? currentStatus,
    DateTime Function()? clock,
  }) => makeTestableWidgetWithScaffold(
    SingleChildScrollView(
      child: ProjectRecommendationsPanel(
        projectId: projectId,
        enabled: enabled,
        currentStatus: currentStatus,
        onOpenTask: onOpenTask,
        onTaskCreated: onTaskCreated,
      ),
    ),
    mediaQueryData: MediaQueryData(size: Size(width, 900)),
    overrides: [
      projectNextStepsProvider(projectId).overrideWith(
        (ref) => withoutSnapshot
            ? Completer<ProjectNextStepsSnapshot>().future
            : Future.syncValue(
                ProjectNextStepsSnapshot(
                  steps: items ?? steps,
                  runCreatedAt: legacyRun ? null : (run ?? runCreatedAt),
                ),
              ),
      ),
      projectPendingChangeSetsProvider(projectId).overrideWith((ref) async {
        pendingReads++;
        return sets;
      }),
      projectRecommendationServiceProvider.overrideWithValue(service),
      projectProposalServiceProvider.overrideWithValue(proposalService),
      projectDetailNowProvider.overrideWithValue(clock ?? () => now),
    ],
  );

  /// Drops the previous tree first: re-pumping a subject in place would keep
  /// the old ProviderScope container and the panel's own state, and a test
  /// could pass on data it never reloaded.
  Future<void> pumpSubject(WidgetTester tester, Widget widget) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(widget);
    await tester.pump();
    await tester.pump();
  }

  DesignSystemButton applyButton(WidgetTester tester) =>
      tester.widget<DesignSystemButton>(
        find.widgetWithText(DesignSystemButton, 'Apply'),
      );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  const updateError = "Couldn't update the recommendation. Please try again.";

  testWidgets('renders the run in order with tags and counts only open steps', (
    tester,
  ) async {
    await pumpSubject(
      tester,
      subject(
        width: 1000,
        items: [
          steps[0],
          step(
            's2',
            'Split the first wave',
            position: 1,
            status: ProjectRecommendationStatus.dismissed,
          ),
          step(
            's3',
            'Brief the elders',
            position: 2,
            status: ProjectRecommendationStatus.resolved,
            createdTaskId: 'task-3',
          ),
        ],
        sets: [proposals],
      ),
    );

    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('1 pending'), findsNWidgets(2));
    expect(
      find.text('Split the first wave'),
      findsNothing,
      reason: 'A dismissed step is off the list — dismissed is dismissed.',
    );
    expect(find.text('Dismissed'), findsNothing);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Open task'), findsOneWidget);
    expect(
      find.text('Undo'),
      findsNothing,
      reason: 'A stored addition is past its undo window.',
    );
    expect(find.text('Needs your OK'), findsOneWidget);
    expect(find.text(statusSentence), findsOneWidget);
    expect(
      find.text('Add all as tasks'),
      findsNothing,
      reason: 'Bulk actions need more than one open step.',
    );
    final tops = [
      'Confirm the escort',
      'Brief the elders',
    ].map((title) => tester.getTopLeft(find.text(title)).dy).toList();
    expect(tops, orderedEquals([...tops]..sort()));

    // The dismissal is not gone, only out of the way: the history discloses it
    // under the open rows, and that is where it can be taken back.
    await tester.tap(find.text('Show history'));
    await tester.pump();
    expect(find.text('Split the first wave'), findsOneWidget);
    expect(find.text('Dismissed'), findsOneWidget);
    expect(
      find.text('Undo'),
      findsOneWidget,
      reason: 'Only the dismissed history row offers Undo.',
    );
  });

  testWidgets(
    'Add task marks the row added, offers Undo for eight seconds and opens '
    'the task',
    (tester) async {
      final creation = Completer<ToolExecutionResult>();
      when(() => service.createTask('s1')).thenAnswer((_) => creation.future);
      final opened = <String>[];
      await pumpSubject(
        tester,
        subject(items: steps.sublist(0, 2), onOpenTask: opened.add),
      );

      await tester.tap(find.text('Add task').first);
      await tester.pump();
      expect(find.text('Creating task…'), findsOneWidget);
      expect(find.text('2 pending'), findsNothing);
      expect(find.text('1 pending'), findsOneWidget);
      creation.complete(
        const ToolExecutionResult(
          success: true,
          output: '',
          mutatedEntityId: 'task-1',
        ),
      );
      await settle(tester);

      verify(() => service.createTask('s1')).called(1);
      expect(find.text('Added'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(
        find.text('Add task'),
        findsOneWidget,
        reason: 'The other step stays open.',
      );
      await tester.tap(find.text('Open task'));
      expect(opened, ['task-1']);

      await tester.pump(ProjectRecommendationsPanel.undoWindow);
      await settle(tester);
      expect(
        find.text('Undo'),
        findsNothing,
        reason: 'The undo window closed.',
      );
      expect(find.text('Added'), findsOneWidget);
    },
  );

  testWidgets('a failed Add task keeps the row with Retry and tries again', (
    tester,
  ) async {
    var calls = 0;
    when(() => service.createTask('s1')).thenAnswer((_) async {
      calls++;
      return ToolExecutionResult(
        success: calls > 1,
        output: calls > 1 ? '' : 'Recommendation is no longer active',
        mutatedEntityId: calls > 1 ? 'task-1' : null,
      );
    });
    await pumpSubject(tester, subject(items: steps.sublist(0, 1)));

    await tester.tap(find.text('Add task'));
    await settle(tester);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining("Couldn't create the task."), findsOneWidget);
    expect(find.text('Confirm the escort'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(calls, 2);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('reports a created task to the host, but never a failed one', (
    tester,
  ) async {
    final created = <String>[];
    var calls = 0;
    when(() => service.createTask('s1')).thenAnswer((_) async {
      calls++;
      return ToolExecutionResult(
        success: calls > 1,
        output: calls > 1 ? '' : 'Recommendation is no longer active',
        mutatedEntityId: calls > 1 ? 'task-1' : null,
      );
    });
    await pumpSubject(
      tester,
      subject(items: steps.sublist(0, 1), onTaskCreated: created.add),
    );

    await tester.tap(find.text('Add task'));
    await settle(tester);
    expect(created, isEmpty);

    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(created, ['task-1']);
  });

  testWidgets(
    'a creation warning surfaces as a toast while the row reads Added',
    (tester) async {
      when(() => service.createTask('s1')).thenAnswer(
        (_) async => const ToolExecutionResult(
          success: true,
          output: '',
          mutatedEntityId: 'task-1',
          errorMessage: 'Agent assignment unavailable',
        ),
      );
      await pumpSubject(tester, subject(items: steps.sublist(0, 1)));

      await tester.tap(find.text('Add task'));
      await settle(tester);

      expect(
        find.textContaining('Agent assignment unavailable'),
        findsOneWidget,
      );
      expect(find.text('Added'), findsOneWidget);
    },
  );

  testWidgets('a task created without an id reads Done rather than Added', (
    tester,
  ) async {
    when(() => service.createTask('s1')).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: ''),
    );
    await pumpSubject(tester, subject(items: steps.sublist(0, 1)));

    await tester.tap(find.text('Add task'));
    await settle(tester);

    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Open task'), findsNothing);
  });

  testWidgets('Dismiss removes the row; the history takes it back', (
    tester,
  ) async {
    when(
      () => service.dismissRecommendation('s1'),
    ).thenAnswer((_) async => true);
    when(
      () => service.restoreRecommendation('s1'),
    ).thenAnswer((_) async => true);
    await pumpSubject(tester, subject(items: steps.sublist(0, 2)));

    await tester.tap(find.text('Dismiss').first);
    await settle(tester);
    verify(() => service.dismissRecommendation('s1')).called(1);
    expect(
      find.text('Confirm the escort'),
      findsNothing,
      reason: 'The dismissed step leaves the list at once.',
    );
    expect(find.text('Split the first wave'), findsOneWidget);

    await tester.tap(find.text('Show history'));
    await tester.pump();
    expect(find.text('Confirm the escort'), findsOneWidget);
    expect(find.text('Dismissed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    verify(() => service.restoreRecommendation('s1')).called(1);
    expect(
      find.text('Dismissed'),
      findsNothing,
      reason: 'Nothing is left in the history to show.',
    );
    expect(
      find.text('Add task'),
      findsNWidgets(2),
      reason: 'The restored step is open again, beside the untouched one.',
    );
  });

  testWidgets('a refused Undo keeps the tag and says so', (tester) async {
    when(
      () => service.restoreRecommendation('s2'),
    ).thenAnswer((_) async => false);
    await pumpSubject(
      tester,
      subject(
        items: [
          steps[0],
          step(
            's2',
            'Split the first wave',
            position: 1,
            status: ProjectRecommendationStatus.dismissed,
          ),
        ],
      ),
    );

    await tester.tap(find.text('Show history'));
    await tester.pump();
    await tester.tap(find.text('Undo'));
    await settle(tester);

    expect(
      find.text('Dismissed'),
      findsOneWidget,
      reason: 'A refused restore leaves the history row exactly as it was.',
    );
    expect(find.text('Split the first wave'), findsOneWidget);
    expect(find.text(updateError), findsOneWidget);
  });

  testWidgets('a thrown dismissal is logged and reported without a crash', (
    tester,
  ) async {
    when(
      () => service.dismissRecommendation('s1'),
    ).thenThrow(StateError('offline'));
    await pumpSubject(tester, subject(items: steps.sublist(0, 1)));

    await tester.tap(find.text('Dismiss'));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Add task'), findsOneWidget);
    expect(find.text(updateError), findsOneWidget);
  });

  testWidgets('Add all and Dismiss all act on every open step in order', (
    tester,
  ) async {
    final added = <String>[];
    when(() => service.createTask(any())).thenAnswer((call) async {
      added.add(call.positionalArguments.single as String);
      return const ToolExecutionResult(
        success: true,
        output: '',
        mutatedEntityId: 'task',
      );
    });
    final dismissed = <String>[];
    when(() => service.dismissRecommendation(any())).thenAnswer((call) async {
      dismissed.add(call.positionalArguments.single as String);
      return true;
    });
    await pumpSubject(
      tester,
      subject(
        width: 1000,
        items: [
          steps[0],
          steps[1],
          step(
            's3',
            'Brief the elders',
            position: 2,
            status: ProjectRecommendationStatus.dismissed,
          ),
          steps[3],
        ],
      ),
    );

    await tester.tap(find.text('Add all as tasks'));
    await settle(tester);
    await settle(tester);
    expect(added, ['s1', 's2', 's4']);
    expect(find.text('Added'), findsNWidgets(3));
    expect(find.text('Add all as tasks'), findsNothing);
    expect(
      find.text('Brief the elders'),
      findsNothing,
      reason: 'The already-dismissed step was never a row to act on.',
    );

    await pumpSubject(
      tester,
      subject(width: 1000, items: steps.sublist(0, 2)),
    );
    await tester.tap(find.text('Dismiss all'));
    await settle(tester);
    await settle(tester);
    expect(dismissed, ['s1', 's2']);
    // Every step is gone from the list; the band says what happened and keeps
    // both dismissals in its history.
    expect(find.textContaining('Last run: 2 dismissed'), findsOneWidget);
    await tester.tap(find.text('Show history'));
    await tester.pump();
    expect(find.text('Dismissed'), findsNWidgets(2));
    expect(find.text('Undo'), findsNWidgets(2));
  });

  testWidgets('a phone shows three rows until Show more', (tester) async {
    await pumpSubject(tester, subject());

    expect(find.text('Confirm the escort'), findsOneWidget);
    expect(find.text('Brief the elders'), findsOneWidget);
    expect(find.text('Stage the krill'), findsNothing);
    expect(find.text('5 pending'), findsOneWidget);

    await tester.tap(find.text('Show 2 more'));
    await tester.pump();
    expect(find.text('Stage the krill'), findsOneWidget);
    expect(find.text('Tag the pathfinders'), findsOneWidget);
    expect(find.textContaining('more'), findsNothing);

    await pumpSubject(tester, subject(width: 1000));
    expect(find.text('Tag the pathfinders'), findsOneWidget);
    expect(find.textContaining('Show '), findsNothing);
  });

  testWidgets('a step settled without a task reads as done and can be '
      'taken back', (tester) async {
    await pumpSubject(
      tester,
      subject(
        width: 1000,
        items: [
          steps[0],
          step(
            's2',
            'Count the sardine crates',
            position: 1,
            status: ProjectRecommendationStatus.resolved,
          ),
        ],
      ),
    );

    expect(find.text('Count the sardine crates'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Open task'), findsNothing);
    expect(
      find.text('1 pending'),
      findsWidgets,
      reason: 'A settled step no longer counts as open.',
    );
    expect(
      find.text('Undo'),
      findsOneWidget,
      reason: 'A step settled without a task can always be reopened.',
    );
  });

  testWidgets(
    'a run decided before the page opened collapses to a summary with history',
    (tester) async {
      await pumpSubject(
        tester,
        subject(
          run: now.subtract(const Duration(minutes: 40)),
          items: [
            step(
              's1',
              'Confirm the escort',
              status: ProjectRecommendationStatus.resolved,
              createdTaskId: 'task-1',
            ),
            step(
              's2',
              'Split the first wave',
              position: 1,
              status: ProjectRecommendationStatus.dismissed,
            ),
          ],
        ),
      );

      expect(
        find.text('Last run: 1 added, 1 dismissed · 40 min ago'),
        findsOneWidget,
      );
      expect(find.text('Confirm the escort'), findsNothing);
      expect(find.textContaining('pending'), findsNothing);

      await tester.tap(find.text('Show history'));
      await tester.pump();
      expect(find.text('Confirm the escort'), findsOneWidget);
      expect(find.text('Split the first wave'), findsOneWidget);
      expect(find.text('Hide history'), findsOneWidget);
    },
  );

  testWidgets(
    "undoing from a decided run's history reopens the step with its controls",
    (tester) async {
      when(
        () => service.restoreRecommendation('s2'),
      ).thenAnswer((_) async => true);
      await pumpSubject(
        tester,
        subject(
          items: [
            step(
              's1',
              'Confirm the escort',
              status: ProjectRecommendationStatus.resolved,
              createdTaskId: 'task-1',
            ),
            step(
              's2',
              'Split the first wave',
              position: 1,
              status: ProjectRecommendationStatus.dismissed,
            ),
          ],
        ),
      );

      // The run was already decided when the page opened, so the band starts
      // collapsed to its summary.
      expect(find.textContaining('Last run:'), findsOneWidget);
      await tester.tap(find.text('Show history'));
      await tester.pump();
      await tester.tap(find.text('Undo'));
      await settle(tester);

      verify(() => service.restoreRecommendation('s2')).called(1);
      // The collapse decision is latched per run, so without reopening it the
      // restored step would stay stuck in the summary as passive history.
      expect(
        find.textContaining('Last run:'),
        findsNothing,
        reason: 'A step is open again, so the band is no longer a summary.',
      );
      expect(find.text('Split the first wave'), findsOneWidget);
      expect(
        find.text('Add task'),
        findsOneWidget,
        reason: 'The restored step is actionable, not passive history.',
      );
      expect(find.text('Dismiss'), findsOneWidget);
    },
  );

  testWidgets(
    'an addition made on the page keeps its row; a dismissal empties the band',
    (tester) async {
      when(() => service.createTask('s1')).thenAnswer(
        (_) async => const ToolExecutionResult(
          success: true,
          output: '',
          mutatedEntityId: 'task-1',
        ),
      );
      when(
        () => service.dismissRecommendation(any()),
      ).thenAnswer((_) async => true);
      await pumpSubject(tester, subject(items: steps.sublist(0, 2)));

      await tester.tap(find.text('Add task').first);
      await settle(tester);
      expect(find.textContaining('Last run:'), findsNothing);
      expect(
        find.text('Confirm the escort'),
        findsOneWidget,
        reason: 'An addition keeps its row, linked to the task it made.',
      );

      await tester.tap(find.text('Dismiss'));
      await settle(tester);

      // The added row stays — it links the task it made — while the dismissed
      // one is off the list, reachable only from the history under it.
      expect(find.text('Confirm the escort'), findsOneWidget);
      expect(find.text('Added'), findsOneWidget);
      expect(find.text('Split the first wave'), findsNothing);
      expect(find.textContaining('Last run:'), findsNothing);

      await tester.tap(find.text('Show history'));
      await tester.pump();
      expect(find.text('Split the first wave'), findsOneWidget);
      expect(find.text('Dismissed'), findsOneWidget);
    },
  );

  testWidgets('an empty run explains itself with when the agent last looked', (
    tester,
  ) async {
    await pumpSubject(tester, subject(items: const []));
    expect(
      find.text('No open suggestions. Last looked 2 h ago.'),
      findsOneWidget,
    );

    await pumpSubject(tester, subject(items: const [], legacyRun: true));
    expect(find.textContaining('No open suggestions.'), findsOneWidget);
  });

  testWidgets('without a snapshot and without proposals nothing renders', (
    tester,
  ) async {
    await pumpSubject(tester, subject(withoutSnapshot: true));
    expect(find.byType(ProjectRecommendationsPanel), findsOneWidget);
    expect(find.text('Up next'), findsNothing);
    expect(find.text('Needs your OK'), findsNothing);

    await pumpSubject(
      tester,
      subject(withoutSnapshot: true, sets: [proposals]),
    );
    expect(find.text('Needs your OK'), findsOneWidget);
    expect(find.text('Up next'), findsNothing);
  });

  testWidgets(
    'proposals apply or reject through the confirmation service and keep '
    'their tag',
    (tester) async {
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      await pumpSubject(tester, subject(items: const [], sets: [proposals]));
      final readsBefore = pendingReads;

      await tester.tap(find.text('Apply'));
      await settle(tester);

      verify(() => proposalService.confirm(proposals, 0)).called(1);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text(statusSentence), findsOneWidget);
      expect(find.text('Apply'), findsNothing);
      expect(
        pendingReads,
        greaterThan(readsBefore),
        reason: 'Only the proposal read is refreshed after a decision.',
      );
      expect(find.text('0 pending'), findsNothing);

      when(
        () => proposalService.reject(any(), any()),
      ).thenAnswer((_) async => true);
      await pumpSubject(tester, subject(items: const [], sets: [proposals]));
      await tester.tap(find.text('Keep as is'));
      await settle(tester);
      verify(() => proposalService.reject(proposals, 0)).called(1);
      expect(find.text('Dismissed'), findsOneWidget);
    },
  );

  testWidgets('a decided proposal offers Undo for eight seconds', (
    tester,
  ) async {
    when(() => proposalService.confirm(any(), any())).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: ''),
    );
    when(() => proposalService.undo(any(), any())).thenAnswer(
      (_) async => true,
    );
    await pumpSubject(tester, subject(items: const [], sets: [proposals]));

    await tester.tap(find.text('Apply'));
    await settle(tester);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    final readsBefore = pendingReads;

    await tester.tap(find.text('Undo'));
    await settle(tester);
    verify(() => proposalService.undo(any(), 0)).called(1);
    expect(find.text('Confirmed'), findsNothing);
    expect(
      find.text('Apply'),
      findsOneWidget,
      reason: 'The proposal is pending again.',
    );
    expect(pendingReads, greaterThan(readsBefore));

    // The window closes on its own.
    await tester.tap(find.text('Apply'));
    await settle(tester);
    expect(find.text('Undo'), findsOneWidget);
    await tester.pump(ProjectRecommendationsPanel.undoWindow);
    await tester.pump();
    expect(find.text('Undo'), findsNothing);
    expect(find.text('Confirmed'), findsOneWidget);
  });

  testWidgets('a refused or unavailable proposal Undo keeps the tag', (
    tester,
  ) async {
    when(() => proposalService.confirm(any(), any())).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: ''),
    );
    when(() => proposalService.undo(any(), any())).thenAnswer(
      (_) async => false,
    );
    await pumpSubject(tester, subject(items: const [], sets: [proposals]));
    await tester.tap(find.text('Apply'));
    await settle(tester);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text(updateError), findsOneWidget);

    when(() => proposalService.canUndo(any(), any())).thenReturn(false);
    await pumpSubject(tester, subject(items: const [], sets: [proposals]));
    await tester.tap(find.text('Apply'));
    await settle(tester);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(
      find.text('Undo'),
      findsNothing,
      reason: 'The service cannot put this one back.',
    );
  });

  testWidgets('a proposal Undo that throws is reported, not swallowed', (
    tester,
  ) async {
    when(() => proposalService.confirm(any(), any())).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: ''),
    );
    when(
      () => proposalService.undo(any(), any()),
    ).thenThrow(StateError('offline'));
    await pumpSubject(tester, subject(items: const [], sets: [proposals]));
    await tester.tap(find.text('Apply'));
    await settle(tester);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text(updateError), findsOneWidget);
  });

  testWidgets('a failed proposal decision keeps the rail and reports it', (
    tester,
  ) async {
    when(() => proposalService.confirm(any(), any())).thenAnswer(
      (_) async => const ToolExecutionResult(success: false, output: 'no'),
    );
    await pumpSubject(tester, subject(items: const [], sets: [proposals]));

    await tester.tap(find.text('Apply'));
    await settle(tester);

    expect(find.text('Apply'), findsOneWidget);
    expect(find.text(updateError), findsOneWidget);
  });

  testWidgets('a disabled panel renders every control inert', (tester) async {
    await pumpSubject(
      tester,
      subject(
        width: 1000,
        enabled: false,
        items: [
          steps[0],
          steps[1],
          step(
            's3',
            'Brief the elders',
            position: 2,
            status: ProjectRecommendationStatus.dismissed,
          ),
        ],
        sets: [proposals],
      ),
    );

    for (final button in tester.widgetList<DesignSystemButton>(
      find.byType(DesignSystemButton),
    )) {
      expect(button.onPressed, isNull, reason: button.label);
    }
    expect(
      find.text('Undo'),
      findsNothing,
      reason: 'Nothing is undoable while disabled.',
    );
    expect(
      find.text('Keep as is'),
      findsOneWidget,
      reason: 'The proposal actions stay visible, inert rather than gone.',
    );
    await tester.tap(find.text('Apply'));
    await tester.pump();
    verifyNever(() => proposalService.confirm(any(), any()));
  });

  testWidgets('bulk work disables the other rows until it finishes', (
    tester,
  ) async {
    final first = Completer<ToolExecutionResult>();
    when(() => service.createTask('s1')).thenAnswer((_) => first.future);
    when(() => service.createTask('s2')).thenAnswer(
      (_) async => const ToolExecutionResult(
        success: true,
        output: '',
        mutatedEntityId: 'task-2',
      ),
    );
    await pumpSubject(
      tester,
      subject(width: 1000, items: steps.sublist(0, 2), sets: [proposals]),
    );

    await tester.tap(find.text('Add all as tasks'));
    await tester.pump();

    expect(find.text('Creating task…'), findsOneWidget);
    final buttons = tester.widgetList<DesignSystemButton>(
      find.byType(DesignSystemButton),
    );
    expect(buttons.map((b) => b.onPressed), everyElement(isNull));
    expect(applyButton(tester).onPressed, isNull);

    first.complete(
      const ToolExecutionResult(
        success: true,
        output: '',
        mutatedEntityId: 'task-1',
      ),
    );
    await settle(tester);
    await settle(tester);
    expect(find.text('Added'), findsNWidgets(2));
    expect(applyButton(tester).onPressed, isNotNull);
  });

  testWidgets('a consumed creation failure shows its message without Retry', (
    tester,
  ) async {
    when(() => service.createTask('s1')).thenAnswer(
      (_) async => const ToolExecutionResult(
        success: false,
        output: 'rollback failed',
        errorMessage: 'Failed to link the new task; rollback failed for t-9',
        nonRetryable: true,
      ),
    );
    await pumpSubject(tester, subject(items: steps.sublist(0, 1)));

    await tester.tap(find.text('Add task'));
    await settle(tester);

    expect(
      find.text('Failed to link the new task; rollback failed for t-9'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Dismiss'), findsOneWidget);
  });

  testWidgets('a refused Undo of an addition keeps the window and the link', (
    tester,
  ) async {
    when(() => service.createTask('s1')).thenAnswer(
      (_) async => const ToolExecutionResult(
        success: true,
        output: '',
        mutatedEntityId: 'task-1',
      ),
    );
    when(
      () => service.restoreRecommendation('s1'),
    ).thenAnswer((_) async => false);
    final opened = <String>[];
    await pumpSubject(
      tester,
      subject(items: steps.sublist(0, 1), onOpenTask: opened.add),
    );
    await tester.tap(find.text('Add task'));
    await settle(tester);

    await tester.tap(find.text('Undo'));
    await settle(tester);

    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Open task'));
    expect(opened, ['task-1']);
    expect(find.text(updateError), findsOneWidget);
  });

  testWidgets('proposals decided in an earlier session stay out of the band', (
    tester,
  ) async {
    final mixed = makeTestChangeSet(
      id: 'set-2',
      agentId: 'agent-1',
      taskId: projectId,
      items: const [
        ChangeItem(
          toolName: 'create_task',
          args: {'title': 'Old decision'},
          humanSummary: 'Create task',
          status: ChangeItemStatus.confirmed,
        ),
        ChangeItem(
          toolName: 'create_task',
          args: {'title': 'Still open'},
          humanSummary: 'Create task',
        ),
      ],
    );
    await pumpSubject(tester, subject(items: const [], sets: [mixed]));

    expect(find.text('Still open'), findsOneWidget);
    expect(find.text('Old decision'), findsNothing);
    expect(find.text('1 pending'), findsOneWidget);
  });

  testWidgets('thrown service calls are reported without a crash', (
    tester,
  ) async {
    when(() => service.createTask('s1')).thenThrow(StateError('offline'));
    when(
      () => proposalService.confirm(any(), any()),
    ).thenThrow(StateError('offline'));
    await pumpSubject(
      tester,
      subject(width: 1000, items: steps.sublist(0, 1), sets: [proposals]),
    );

    await tester.tap(find.text('Add task'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Apply'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Apply'), findsOneWidget);
    expect(find.text(updateError), findsOneWidget);
  });

  testWidgets(
    'disposing during a pending action completes without stale UI writes',
    (tester) async {
      final pending = Completer<bool>();
      when(
        () => service.dismissRecommendation('s1'),
      ).thenAnswer((_) => pending.future);
      await pumpSubject(tester, subject(items: steps.sublist(0, 1)));

      await tester.tap(find.text('Dismiss'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      pending.complete(true);
      await tester.pump();

      expect(tester.takeException(), isNull);
      verify(() => service.dismissRecommendation('s1')).called(1);
    },
  );

  group('band layout', () {
    /// The bands' hairline frames, outermost first.
    Finder bandFrames() => find.byWidgetPredicate((widget) {
      if (widget is! Container) return false;
      final decoration = widget.decoration;
      return decoration is BoxDecoration &&
          decoration.border is Border &&
          (decoration.border! as Border).top.width > 0 &&
          (decoration.border! as Border).bottom.width == 0;
    });

    testWidgets('the hairlines span the card while the content keeps the '
        'reading measure', (tester) async {
      await pumpSubject(tester, subject(width: 1400, sets: [proposals]));

      final panel = tester.getRect(find.byType(ProjectRecommendationsPanel));
      expect(bandFrames(), findsNWidgets(2));
      for (final frame in bandFrames().evaluate()) {
        final rect = tester.getRect(find.byWidget(frame.widget));
        expect(rect.left, panel.left);
        expect(rect.right, panel.right);
      }
      final addAll = tester.getRect(find.text('Add all as tasks'));
      expect(
        addAll.right,
        lessThan(panel.left + TldrBody.maxReadingWidth + 40),
        reason: 'The header actions end at the reading measure, not the card.',
      );
    });

    testWidgets('on a wide card the bulk actions sit in the band header', (
      tester,
    ) async {
      await pumpSubject(tester, subject(width: 1000));

      // In the band's header, after the heading, affirmative first.
      final heading = tester.getRect(find.text('Up next'));
      final addAll = tester.getRect(find.text('Add all as tasks'));
      final dismissAll = tester.getRect(find.text('Dismiss all'));
      expect(addAll.top, greaterThanOrEqualTo(heading.top));
      expect(addAll.left, lessThan(dismissAll.left));
      expect(
        addAll.top,
        lessThan(tester.getRect(find.text('Confirm the escort')).top),
        reason: 'Above the rows they act on, not under the last one.',
      );
    });

    testWidgets('a single open step offers no bulk actions', (tester) async {
      await pumpSubject(tester, subject(items: steps.sublist(0, 1)));

      expect(find.text('Add all as tasks'), findsNothing);
      expect(find.text('Dismiss all'), findsNothing);
    });

    testWidgets('the rows are one list with a hairline between each', (
      tester,
    ) async {
      await pumpSubject(
        tester,
        subject(width: 1000, items: steps.sublist(0, 3), sets: [proposals]),
      );

      // Three steps, one proposal: two dividers in the first list, none in
      // the second.
      expect(find.byType(DesignSystemDivider), findsNWidgets(2));
      final first = tester.getRect(find.text('Confirm the escort'));
      final second = tester.getRect(find.text('Split the first wave'));
      final divider = tester.getRect(find.byType(DesignSystemDivider).first);
      expect(divider.top, greaterThan(first.bottom));
      expect(divider.bottom, lessThan(second.top));
    });

    testWidgets('a phone says the steps can be swiped', (tester) async {
      await pumpSubject(tester, subject());

      expect(
        find.text('Swipe a step right to add it, left to dismiss it.'),
        findsOneWidget,
      );
    });

    for (final (label, width, enabled) in [
      ('a wide card', 1000.0, true),
      ('a disabled panel', 390.0, false),
    ]) {
      testWidgets('$label offers no swipe hint', (tester) async {
        await pumpSubject(tester, subject(width: width, enabled: enabled));

        expect(find.text('Confirm the escort'), findsOneWidget);
        expect(
          find.text('Swipe a step right to add it, left to dismiss it.'),
          findsNothing,
        );
      });
    }
  });

  group('proposed tasks and changes', () {
    void stubDecisions() {
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      when(
        () => proposalService.reject(any(), any()),
      ).thenAnswer((_) async => true);
    }

    testWidgets('a proposed task joins Up next with the step grammar', (
      tester,
    ) async {
      stubDecisions();
      await pumpSubject(
        tester,
        subject(width: 1000, items: steps.sublist(0, 1), sets: [taskProposals]),
      );

      expect(find.text('Needs your OK'), findsNothing);
      expect(find.text('2 pending'), findsOneWidget);
      final task = tester.getRect(find.text('Pack fish'));
      expect(
        task.top,
        greaterThan(tester.getRect(find.text('Confirm the escort')).bottom),
        reason: 'Proposed tasks close the list of steps.',
      );
      expect(
        find.textContaining('Task the agent wants to create'),
        findsOneWidget,
      );
      // One divider between the step and the proposed task: one list.
      expect(find.byType(DesignSystemDivider), findsOneWidget);

      await tester.tap(find.text('Add task').last);
      await settle(tester);
      verify(() => proposalService.confirm(taskProposals, 0)).called(1);
    });

    testWidgets('dismissing a proposed task rejects it', (tester) async {
      stubDecisions();
      await pumpSubject(
        tester,
        subject(width: 1000, items: const [], sets: [taskProposals]),
      );

      await tester.tap(find.text('Dismiss'));
      await settle(tester);
      verify(() => proposalService.reject(taskProposals, 0)).called(1);
    });

    testWidgets('without a snapshot a proposed task still opens Up next', (
      tester,
    ) async {
      await pumpSubject(
        tester,
        subject(withoutSnapshot: true, sets: [taskProposals]),
      );

      expect(find.text('Up next'), findsOneWidget);
      expect(find.text('Pack fish'), findsOneWidget);
      expect(find.text('1 pending'), findsOneWidget);
    });

    testWidgets('under an empty run a proposed task keeps a list of its own', (
      tester,
    ) async {
      await pumpSubject(
        tester,
        subject(items: const [], sets: [taskProposals]),
      );

      final empty = tester.getRect(find.textContaining('No open suggestions.'));
      expect(
        tester.getRect(find.text('Pack fish')).top,
        greaterThan(empty.bottom),
      );
    });

    testWidgets('under a decided run a proposed task keeps a list of its own', (
      tester,
    ) async {
      await pumpSubject(
        tester,
        subject(
          items: [
            step(
              's1',
              'Confirm the escort',
              status: ProjectRecommendationStatus.resolved,
              createdTaskId: 'task-1',
            ),
          ],
          sets: [taskProposals],
        ),
      );

      expect(find.text('Confirm the escort'), findsNothing);
      expect(find.text('Pack fish'), findsOneWidget);
      expect(find.text('1 pending'), findsOneWidget);
    });

    for (final add in [true, false]) {
      testWidgets(
        '${add ? 'Add all' : 'Dismiss all'} reaches the proposed tasks '
        'after the steps',
        (tester) async {
          stubDecisions();
          // The step's decision is held open: the proposal must wait for it,
          // not merely be called after it.
          final stepDone = Completer<void>();
          when(() => service.createTask('s1')).thenAnswer((_) async {
            await stepDone.future;
            return const ToolExecutionResult(
              success: true,
              output: '',
              mutatedEntityId: 'task-1',
            );
          });
          when(() => service.dismissRecommendation('s1')).thenAnswer((_) async {
            await stepDone.future;
            return true;
          });
          await pumpSubject(
            tester,
            subject(
              width: 1000,
              items: steps.sublist(0, 1),
              sets: [taskProposals],
            ),
          );

          await tester.tap(
            find.text(add ? 'Add all as tasks' : 'Dismiss all'),
          );
          await settle(tester);

          if (add) {
            verify(() => service.createTask('s1')).called(1);
            verifyNever(() => proposalService.confirm(any(), any()));
          } else {
            verify(() => service.dismissRecommendation('s1')).called(1);
            verifyNever(() => proposalService.reject(any(), any()));
          }

          stepDone.complete();
          await settle(tester);
          await settle(tester);

          if (add) {
            verify(() => proposalService.confirm(taskProposals, 0)).called(1);
          } else {
            verify(() => proposalService.reject(taskProposals, 0)).called(1);
          }
        },
      );
    }

    testWidgets('a status change reads before and after when the current '
        'status is known', (tester) async {
      await pumpSubject(
        tester,
        subject(
          items: const [],
          sets: [proposals],
          currentStatus: ProjectStatus.active(
            id: 'status-1',
            createdAt: now,
            utcOffset: 0,
          ),
        ),
      );

      expect(find.text('Needs your OK'), findsOneWidget);
      expect(find.textContaining('Monitoring'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.textContaining('Monitoring'))
            .textSpan!
            .toPlainText(),
        contains('Active'),
      );
      expect(find.text(statusSentence), findsNothing);
    });
  });

  group('order and compact layout', () {
    ChangeSetEntity tasks(List<(String, String?)> items) => makeTestChangeSet(
      id: 'set-ranked',
      agentId: 'agent-1',
      taskId: projectId,
      items: [
        for (final (title, priority) in items)
          ChangeItem(
            toolName: 'create_task',
            args: {'title': title, 'priority': ?priority},
            humanSummary: 'Create task',
          ),
      ],
    );

    double top(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text)).dy;

    testWidgets('a proposed task stands ahead of the steps it outranks, and '
        'ties keep the order they came in', (tester) async {
      await pumpSubject(
        tester,
        subject(
          width: 1000,
          items: steps.sublist(0, 2),
          sets: [
            tasks([
              ('Later medium', null),
              ('Urgent one', 'CRITICAL'),
              ('Also urgent', 'CRITICAL'),
              ('Odd priority', 'WHENEVER'),
            ]),
          ],
        ),
      );

      expect(top(tester, 'Urgent one'), lessThan(top(tester, 'Also urgent')));
      expect(
        top(tester, 'Also urgent'),
        lessThan(top(tester, 'Confirm the escort')),
      );
      expect(
        top(tester, 'Split the first wave'),
        lessThan(top(tester, 'Later medium')),
        reason: 'A tie with a step keeps the step first.',
      );
      expect(
        top(tester, 'Later medium'),
        lessThan(top(tester, 'Odd priority')),
      );
    });

    testWidgets('on a phone an urgent proposal is inside the cap and the '
        'rest wait behind Show more', (tester) async {
      await pumpSubject(
        tester,
        subject(
          items: steps.sublist(0, 3),
          sets: [
            tasks([('Urgent one', 'CRITICAL'), ('Later medium', null)]),
          ],
        ),
      );

      expect(find.text('Urgent one'), findsOneWidget);
      expect(find.text('Brief the elders'), findsNothing);
      expect(find.text('Later medium'), findsNothing);
      expect(find.text('Show 2 more'), findsOneWidget);

      await tester.tap(find.text('Show 2 more'));
      await settle(tester);
      expect(
        top(tester, 'Brief the elders'),
        lessThan(top(tester, 'Later medium')),
        reason: 'Expanding appends; nothing already read moves.',
      );
    });

    testWidgets('on a phone the bulk actions follow Show more under the list', (
      tester,
    ) async {
      await pumpSubject(tester, subject());

      // On a line of their own under Show more, so the expander is never
      // read as one of them.
      final showMore = tester.getRect(find.text('Show 2 more'));
      final addAll = tester.getRect(find.text('Add all as tasks'));
      expect(addAll.top, greaterThanOrEqualTo(showMore.bottom));
      expect(
        addAll.top,
        greaterThan(top(tester, 'Brief the elders')),
        reason: 'Under the list, never between the heading and its rows.',
      );
    });

    testWidgets('on a phone the swipe hint comes before the rows, and the '
        'bulk actions start on their left edge', (tester) async {
      await pumpSubject(tester, subject());

      final hint = tester.getRect(
        find.text('Swipe a step right to add it, left to dismiss it.'),
      );
      expect(hint.bottom, lessThanOrEqualTo(top(tester, 'Confirm the escort')));
      // Affirmative first in reading order, whether or not the pair wraps.
      final add = tester.getTopLeft(find.text('Add all as tasks'));
      final dismiss = tester.getTopLeft(find.text('Dismiss all'));
      expect(
        add.dy < dismiss.dy || (add.dy == dismiss.dy && add.dx < dismiss.dx),
        isTrue,
      );
      Rect action(String label) => tester.getRect(
        find.widgetWithText(DesignSystemInlineAction, label),
      );
      expect(
        action('Add all as tasks').left,
        action('Show 2 more').left,
        reason: 'Start-aligned under the list, on one edge with Show more.',
      );
    });

    testWidgets('Dismiss all speaks no louder than a row Dismiss', (
      tester,
    ) async {
      await pumpSubject(tester, subject(width: 1000));

      DesignSystemInlineAction action(String label) =>
          tester.widget<DesignSystemInlineAction>(
            find.widgetWithText(DesignSystemInlineAction, label).first,
          );
      expect(action('Dismiss all').ink, action('Dismiss').ink);
      expect(action('Add all as tasks').ink, isNot(action('Dismiss all').ink));
    });

    testWidgets('on a phone with no steps, proposed tasks carry the bulk '
        'actions under their list', (tester) async {
      await pumpSubject(
        tester,
        subject(
          withoutSnapshot: true,
          sets: [
            tasks([('First', null), ('Second', null)]),
          ],
        ),
      );

      expect(
        top(tester, 'Add all as tasks'),
        greaterThan(top(tester, 'Second')),
      );
    });

    testWidgets('under a decided run, proposed tasks carry the bulk actions '
        'under their list', (tester) async {
      await pumpSubject(
        tester,
        subject(
          items: [
            step(
              's1',
              'Confirm the escort',
              status: ProjectRecommendationStatus.resolved,
              createdTaskId: 'task-1',
            ),
          ],
          sets: [
            tasks([('First', null), ('Second', null)]),
          ],
        ),
      );

      expect(
        top(tester, 'Add all as tasks'),
        greaterThan(top(tester, 'Second')),
      );
    });

    testWidgets('compact is the card width, not the window', (tester) async {
      await pumpSubject(
        tester,
        makeTestableWidgetWithScaffold(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: ProjectRecommendationsPanel(projectId: projectId),
              ),
            ),
          ),
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
          overrides: [
            projectNextStepsProvider(projectId).overrideWith(
              (ref) async => ProjectNextStepsSnapshot(
                steps: steps,
                runCreatedAt: runCreatedAt,
              ),
            ),
            projectPendingChangeSetsProvider(
              projectId,
            ).overrideWith((ref) async => const <AgentDomainEntity>[]),
            projectRecommendationServiceProvider.overrideWithValue(service),
            projectProposalServiceProvider.overrideWithValue(proposalService),
            projectDetailNowProvider.overrideWithValue(() => now),
          ],
        ),
      );

      expect(find.text('Show 2 more'), findsOneWidget);
      expect(
        find.text('Swipe a step right to add it, left to dismiss it.'),
        findsOneWidget,
      );
    });

    testWidgets('an applied status change keeps its before while Undo is '
        'on offer', (tester) async {
      // The status write landed: the dispatcher names the project it changed.
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(
          success: true,
          output: '',
          mutatedEntityId: projectId,
        ),
      );
      ProjectStatus status(String kind) => kind == 'active'
          ? ProjectStatus.active(id: 'a', createdAt: now, utcOffset: 0)
          : ProjectStatus.monitoring(id: 'm', createdAt: now, utcOffset: 0);
      String line() => tester
          .widget<Text>(find.textContaining('Monitoring'))
          .textSpan!
          .toPlainText();

      await pumpSubject(
        tester,
        subject(
          items: const [],
          sets: [proposals],
          currentStatus: status('active'),
        ),
      );
      await tester.tap(find.text('Apply'));
      await settle(tester);
      // The page rebuilds with the status the proposal just applied; the
      // same panel state must keep reading what it changed from.
      await tester.pumpWidget(
        subject(
          items: const [],
          sets: [proposals],
          currentStatus: status('monitoring'),
        ),
      );
      await settle(tester);

      expect(find.text('Confirmed'), findsOneWidget);
      expect(line(), 'Status\uFFFCActive\uFFFCMonitoring');
    });

    ChangeSetEntity fourTasks() => tasks([
      ('One', null),
      ('Two', null),
      ('Three', null),
      ('Four', null),
    ]);

    Widget panelWith({
      required Future<ProjectNextStepsSnapshot> Function() snapshot,
      required List<AgentDomainEntity> Function() sets,
      bool enabled = true,
    }) => makeTestableWidgetWithScaffold(
      SingleChildScrollView(
        child: ProjectRecommendationsPanel(
          projectId: projectId,
          enabled: enabled,
        ),
      ),
      mediaQueryData: const MediaQueryData(size: Size(390, 900)),
      overrides: [
        projectNextStepsProvider(projectId).overrideWith((ref) => snapshot()),
        projectPendingChangeSetsProvider(
          projectId,
        ).overrideWith((ref) async => sets()),
        projectRecommendationServiceProvider.overrideWithValue(service),
        projectProposalServiceProvider.overrideWithValue(proposalService),
        projectDetailNowProvider.overrideWithValue(() => now),
      ],
    );

    testWidgets('an empty run arriving leaves the proposed tasks mounted', (
      tester,
    ) async {
      final run = Completer<ProjectNextStepsSnapshot>();
      await pumpSubject(
        tester,
        panelWith(snapshot: () => run.future, sets: () => [fourTasks()]),
      );
      final before = tester.element(find.text('One'));

      run.complete(
        ProjectNextStepsSnapshot(steps: const [], runCreatedAt: runCreatedAt),
      );
      await settle(tester);

      expect(find.textContaining('No open suggestions.'), findsOneWidget);
      expect(
        identical(tester.element(find.text('One')), before),
        isTrue,
        reason: 'The rows keep their elements, so focus stays put.',
      );
    });

    testWidgets('a run arriving with steps leaves the proposed tasks mounted', (
      tester,
    ) async {
      final run = Completer<ProjectNextStepsSnapshot>();
      await pumpSubject(
        tester,
        panelWith(
          snapshot: () => run.future,
          sets: () => [
            tasks([('One', null)]),
          ],
        ),
      );
      final before = tester.element(find.text('One'));

      run.complete(
        ProjectNextStepsSnapshot(
          steps: steps.sublist(0, 1),
          runCreatedAt: runCreatedAt,
        ),
      );
      await settle(tester);

      expect(find.text('Confirm the escort'), findsOneWidget);
      expect(identical(tester.element(find.text('One')), before), isTrue);
    });

    testWidgets('the first run arriving keeps what Show more opened', (
      tester,
    ) async {
      final run = Completer<ProjectNextStepsSnapshot>();
      await pumpSubject(
        tester,
        panelWith(snapshot: () => run.future, sets: () => [fourTasks()]),
      );
      await tester.tap(find.text('Show 1 more'));
      await settle(tester);
      expect(find.text('Four'), findsOneWidget);

      run.complete(
        ProjectNextStepsSnapshot(steps: const [], runCreatedAt: runCreatedAt),
      );
      await settle(tester);

      expect(find.text('Four'), findsOneWidget);
    });

    testWidgets('Show more waits while a sweep holds the band', (
      tester,
    ) async {
      final first = Completer<ToolExecutionResult>();
      when(
        () => proposalService.confirm(any(), any()),
      ).thenAnswer((_) => first.future);
      await pumpSubject(
        tester,
        subject(withoutSnapshot: true, sets: [fourTasks()]),
      );

      await tester.tap(find.text('Add all as tasks'));
      await settle(tester);
      await tester.tap(find.text('Show 1 more'));
      await settle(tester);
      expect(find.text('Four'), findsNothing);

      first.complete(const ToolExecutionResult(success: true, output: ''));
      await settle(tester);
    });

    testWidgets('a proposed task being decided does not earn the hint', (
      tester,
    ) async {
      const hint = 'Swipe a step right to add it, left to dismiss it.';
      final confirm = Completer<ToolExecutionResult>();
      when(
        () => proposalService.confirm(any(), any()),
      ).thenAnswer((_) => confirm.future);
      await pumpSubject(
        tester,
        subject(
          withoutSnapshot: true,
          sets: [
            tasks([('One', null)]),
          ],
        ),
      );
      expect(find.text(hint), findsOneWidget);

      await tester.tap(find.text('Add task'));
      await settle(tester);
      expect(find.text(hint), findsNothing);

      confirm.complete(const ToolExecutionResult(success: true, output: ''));
      await settle(tester);
    });

    testWidgets('a decided proposal keeps its slot when its set leaves the '
        'pending read', (tester) async {
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      ChangeSetEntity single(String id, String title) => makeTestChangeSet(
        id: id,
        agentId: 'agent-1',
        taskId: projectId,
        items: [
          ChangeItem(
            toolName: 'create_task',
            args: {'title': title},
            humanSummary: 'Create task',
          ),
        ],
      );
      var sets = <AgentDomainEntity>[
        single('a', 'One'),
        single('b', 'Two'),
        single('c', 'Three'),
        single('d', 'Four'),
      ];
      await pumpSubject(
        tester,
        panelWith(
          snapshot: () => Completer<ProjectNextStepsSnapshot>().future,
          sets: () => sets,
        ),
      );

      await tester.tap(find.text('Add task').first);
      sets = sets.sublist(1);
      await settle(tester);

      expect(find.text('One'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Four'), findsNothing);
      expect(top(tester, 'One'), lessThan(top(tester, 'Two')));
    });

    testWidgets('Add all takes proposed tasks in the order they are shown', (
      tester,
    ) async {
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      final set = tasks([('Low one', 'LOW'), ('Urgent one', 'CRITICAL')]);
      await pumpSubject(
        tester,
        subject(width: 1000, withoutSnapshot: true, sets: [set]),
      );
      expect(top(tester, 'Urgent one'), lessThan(top(tester, 'Low one')));

      await tester.tap(find.text('Add all as tasks'));
      await settle(tester);
      await settle(tester);

      verifyInOrder([
        () => proposalService.confirm(set, 1),
        () => proposalService.confirm(set, 0),
      ]);
    });

    testWidgets('a newer run folds back what Show more opened', (
      tester,
    ) async {
      var run = ProjectNextStepsSnapshot(
        steps: steps,
        runCreatedAt: runCreatedAt,
      );
      await pumpSubject(
        tester,
        panelWith(snapshot: () async => run, sets: () => const []),
      );
      await tester.tap(find.text('Show 2 more'));
      await settle(tester);
      expect(find.text('Tag the pathfinders'), findsOneWidget);

      run = ProjectNextStepsSnapshot(
        steps: steps,
        runCreatedAt: runCreatedAt.add(const Duration(hours: 1)),
      );
      ProviderScope.containerOf(
        tester.element(find.byType(ProjectRecommendationsPanel)),
      ).invalidate(projectNextStepsProvider(projectId));
      await settle(tester);

      expect(find.text('Tag the pathfinders'), findsNothing);
      expect(find.text('Show 2 more'), findsOneWidget);
    });

    testWidgets('a disabled panel does not expand behind Show more', (
      tester,
    ) async {
      await pumpSubject(
        tester,
        subject(withoutSnapshot: true, sets: [fourTasks()], enabled: false),
      );

      await tester.tap(find.text('Show 1 more'));
      await settle(tester);

      expect(find.text('Four'), findsNothing);
    });

    testWidgets('the row list keeps its element as the hint and the bulk '
        'line go', (tester) async {
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      await pumpSubject(
        tester,
        subject(
          withoutSnapshot: true,
          sets: [
            tasks([('One', null), ('Two', null)]),
          ],
        ),
      );
      final rows = find.byKey(const ValueKey('project-up-next-rows'));
      final before = tester.element(rows);
      expect(find.text('Add all as tasks'), findsOneWidget);

      await tester.tap(find.text('Add task').first);
      await settle(tester);
      await tester.tap(find.text('Add task').first);
      await settle(tester);

      expect(
        find.text('Swipe a step right to add it, left to dismiss it.'),
        findsNothing,
      );
      expect(find.text('Add all as tasks'), findsNothing);
      expect(identical(tester.element(rows), before), isTrue);
    });

    testWidgets('the swipe hint stands down while a sweep holds every row', (
      tester,
    ) async {
      const hint = 'Swipe a step right to add it, left to dismiss it.';
      final first = Completer<ToolExecutionResult>();
      when(
        () => proposalService.confirm(any(), any()),
      ).thenAnswer((_) => first.future);
      await pumpSubject(
        tester,
        subject(
          withoutSnapshot: true,
          sets: [
            tasks([('One', null), ('Two', null)]),
          ],
        ),
      );
      expect(find.text(hint), findsOneWidget);

      await tester.tap(find.text('Add all as tasks'));
      await settle(tester);
      expect(find.text(hint), findsNothing);

      first.complete(const ToolExecutionResult(success: true, output: ''));
      await settle(tester);
    });

    testWidgets('on a phone, proposed tasks without a run keep the cap and '
        'the swipe hint', (tester) async {
      await pumpSubject(
        tester,
        subject(withoutSnapshot: true, sets: [fourTasks()]),
      );

      expect(
        find.text('Swipe a step right to add it, left to dismiss it.'),
        findsOneWidget,
      );
      expect(find.text('Four'), findsNothing);
      await tester.tap(find.text('Show 1 more'));
      await settle(tester);
      expect(find.text('Four'), findsOneWidget);
    });

    testWidgets('the hint follows the rows on screen: decided ones above a '
        'hidden open one do not earn it', (tester) async {
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      const hint = 'Swipe a step right to add it, left to dismiss it.';
      await pumpSubject(
        tester,
        subject(withoutSnapshot: true, sets: [fourTasks()]),
      );
      expect(find.text(hint), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Add task').first);
        await settle(tester);
      }

      expect(find.text('Confirmed'), findsNWidgets(3));
      expect(find.text('Four'), findsNothing);
      expect(find.text(hint), findsNothing);

      await tester.tap(find.text('Show 1 more'));
      await settle(tester);
      expect(find.text('Four'), findsOneWidget);
      expect(find.text(hint), findsOneWidget);
    });

    testWidgets('under an empty run, proposed tasks keep the cap', (
      tester,
    ) async {
      await pumpSubject(tester, subject(items: const [], sets: [fourTasks()]));

      expect(find.text('Four'), findsNothing);
      expect(find.text('Show 1 more'), findsOneWidget);
      expect(
        find.text('Swipe a step right to add it, left to dismiss it.'),
        findsOneWidget,
      );
    });

    testWidgets('a wide card lists every proposed task', (tester) async {
      await pumpSubject(
        tester,
        subject(width: 1000, withoutSnapshot: true, sets: [fourTasks()]),
      );

      expect(find.text('Four'), findsOneWidget);
      expect(find.textContaining('more'), findsNothing);
    });

    testWidgets('Needs your OK arriving above keeps Up next mounted', (
      tester,
    ) async {
      var sets = const <AgentDomainEntity>[];
      await pumpSubject(
        tester,
        makeTestableWidgetWithScaffold(
          const SingleChildScrollView(
            child: ProjectRecommendationsPanel(projectId: projectId),
          ),
          mediaQueryData: const MediaQueryData(size: Size(1000, 900)),
          overrides: [
            projectNextStepsProvider(projectId).overrideWith(
              (ref) async => ProjectNextStepsSnapshot(
                steps: steps.sublist(0, 1),
                runCreatedAt: runCreatedAt,
              ),
            ),
            projectPendingChangeSetsProvider(
              projectId,
            ).overrideWith((ref) async => sets),
            projectRecommendationServiceProvider.overrideWithValue(service),
            projectProposalServiceProvider.overrideWithValue(proposalService),
            projectDetailNowProvider.overrideWithValue(() => now),
          ],
        ),
      );
      final upNext = find.byKey(const ValueKey('project-band-up-next'));
      final before = tester.element(upNext);

      sets = [proposals];
      ProviderScope.containerOf(
        before,
      ).invalidate(projectPendingChangeSetsProvider(projectId));
      await settle(tester);

      expect(top(tester, 'Needs your OK'), lessThan(top(tester, 'Up next')));
      expect(
        identical(tester.element(upNext), before),
        isTrue,
        reason: 'The band keeps its element, so its rows keep their state.',
      );
    });

    testWidgets("a slow sweep restarts each row's Undo when it ends", (
      tester,
    ) async {
      final second = Completer<ToolExecutionResult>();
      when(() => service.createTask('s1')).thenAnswer(
        (_) async => const ToolExecutionResult(
          success: true,
          output: '',
          mutatedEntityId: 'task-1',
        ),
      );
      when(() => service.createTask('s2')).thenAnswer((_) => second.future);
      // The panel's clock moves with the timers, so a deadline computed from
      // the sweep's start would already have passed when it ends.
      await pumpSubject(
        tester,
        subject(
          width: 1000,
          items: steps.sublist(0, 2),
          clock: () => tester.binding.clock.now(),
        ),
      );

      await tester.tap(find.text('Add all as tasks'));
      await settle(tester);
      // The first row's window would run out while the sweep holds it.
      await tester.pump(
        ProjectRecommendationsPanel.undoWindow + const Duration(seconds: 1),
      );
      second.complete(
        const ToolExecutionResult(
          success: true,
          output: '',
          mutatedEntityId: 'task-2',
        ),
      );
      await settle(tester);

      expect(find.text('Undo'), findsNWidgets(2));
      await tester.pump(
        ProjectRecommendationsPanel.undoWindow + const Duration(seconds: 1),
      );
      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('a confirmed status change that wrote nothing shows no '
        'transition', (tester) async {
      // The project had already moved on: success, but no entity changed.
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      await pumpSubject(
        tester,
        subject(
          items: const [],
          sets: [proposals],
          currentStatus: ProjectStatus.active(
            id: 'a',
            createdAt: now,
            utcOffset: 0,
          ),
        ),
      );
      expect(find.byIcon(LottiIcons.forward), findsOneWidget);

      await tester.tap(find.text('Apply'));
      await settle(tester);

      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text(statusSentence), findsOneWidget);
      expect(find.byIcon(LottiIcons.forward), findsNothing);
    });

    testWidgets('a proposed task being decided leaves the bulk sweep', (
      tester,
    ) async {
      final confirm = Completer<ToolExecutionResult>();
      when(
        () => proposalService.confirm(any(), any()),
      ).thenAnswer((_) => confirm.future);
      await pumpSubject(
        tester,
        subject(
          width: 1000,
          withoutSnapshot: true,
          sets: [
            tasks([('One', null), ('Two', null)]),
          ],
        ),
      );
      expect(find.text('Dismiss all'), findsOneWidget);

      await tester.tap(find.text('Add task').first);
      await settle(tester);

      expect(find.text('Dismiss all'), findsNothing);
      expect(find.text('Add all as tasks'), findsNothing);
      expect(find.text('1 pending'), findsOneWidget);

      confirm.complete(const ToolExecutionResult(success: true, output: ''));
      await settle(tester);
    });

    testWidgets('Show history waits while a sweep holds the band', (
      tester,
    ) async {
      final first = Completer<ToolExecutionResult>();
      when(
        () => proposalService.confirm(any(), any()),
      ).thenAnswer((_) => first.future);
      await pumpSubject(
        tester,
        subject(
          width: 1000,
          items: [
            step(
              's1',
              'Confirm the escort',
              status: ProjectRecommendationStatus.resolved,
              createdTaskId: 'task-1',
            ),
          ],
          sets: [
            tasks([('One', null), ('Two', null)]),
          ],
        ),
      );

      await tester.tap(find.text('Add all as tasks'));
      await settle(tester);
      await tester.tap(find.text('Show history'));
      await settle(tester);
      expect(find.text('Hide history'), findsNothing);

      first.complete(const ToolExecutionResult(success: true, output: ''));
      await settle(tester);
      await settle(tester);
      await tester.tap(find.text('Show history'));
      await settle(tester);
      expect(find.text('Hide history'), findsOneWidget);
    });

    testWidgets("the open list's Show history waits for a sweep and a "
        'disabled panel', (tester) async {
      final first = Completer<ToolExecutionResult>();
      when(() => service.createTask('s2')).thenAnswer((_) => first.future);
      when(() => service.createTask('s3')).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      final items = [
        step(
          's1',
          'Confirm the escort',
          status: ProjectRecommendationStatus.resolved,
          createdTaskId: 'task-1',
        ),
        step('s2', 'Split the first wave', position: 1),
        step('s3', 'Brief the elders', position: 2),
      ];
      await pumpSubject(tester, subject(width: 1000, items: items));

      await tester.tap(find.text('Add all as tasks'));
      await settle(tester);
      await tester.tap(find.text('Show history'));
      await settle(tester);
      expect(find.text('Hide history'), findsNothing);

      first.complete(
        const ToolExecutionResult(
          success: true,
          output: '',
          mutatedEntityId: 'task-2',
        ),
      );
      await settle(tester);
      await settle(tester);

      await pumpSubject(
        tester,
        subject(width: 1000, items: items, enabled: false),
      );
      await tester.tap(find.text('Show history'));
      await settle(tester);
      expect(find.text('Hide history'), findsNothing);
    });

    testWidgets('a pending change leads, and stays first once decided', (
      tester,
    ) async {
      when(() => proposalService.confirm(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: ''),
      );
      await pumpSubject(
        tester,
        subject(width: 1000, items: steps.sublist(0, 1), sets: [proposals]),
      );

      expect(top(tester, 'Needs your OK'), lessThan(top(tester, 'Up next')));

      await tester.tap(find.text('Apply'));
      await settle(tester);

      expect(find.text('Confirmed'), findsOneWidget);
      expect(
        top(tester, 'Needs your OK'),
        lessThan(top(tester, 'Up next')),
        reason: 'Deciding must not move the row out from under the tap.',
      );
    });
  });
}
