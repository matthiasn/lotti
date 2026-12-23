import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposals_section_part.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/ui/goal_suggestions_band.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_utils.dart';
import '../helpers/goal_habit_fixtures.dart';

void main() {
  const agentId = 'goal-1';
  setUpAll(registerAllFallbackValues);

  late MockChangeSetConfirmationService service;
  late MockUpdateNotifications notifications;
  late MockDomainLogger logger;

  setUp(() async {
    await setUpTestGetIt();
    service = MockChangeSetConfirmationService();
    notifications = MockUpdateNotifications();
    logger = MockDomainLogger();
    when(() => notifications.notify(any())).thenReturn(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });
  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    await tearDownTestGetIt();
  });

  ChangeSetEntity habitDay(String day) => makeTestChangeSet(
    id: 'set-$day',
    agentId: agentId,
    taskId: agentId,
    items: [
      ChangeItem(
        toolName: 'propose_goal_habit_done',
        args: {
          'habitId': 'habit-stretch',
          'day': day,
          'title': 'Stretch on the ice shelf',
        },
        humanSummary: 'Mark done: Stretch on the ice shelf on $day',
      ),
    ],
  );

  final saturday = habitDay('2026-08-15');
  final friday = habitDay('2026-08-14');
  const saturdayRow =
      'Habit · Mark done: Stretch on the ice shelf, Saturday, August 15';
  const fridayRow =
      'Habit · Mark done: Stretch on the ice shelf, Friday, August 14';

  Future<void> pump(
    WidgetTester tester,
    UnifiedSuggestionList list, {
    bool showHistory = false,
    List<GoalHabitMatch> matches = const [],
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        SingleChildScrollView(
          child: GoalSuggestionsBand(
            agentId: agentId,
            showHistory: showHistory,
          ),
        ),
        overrides: <Override>[
          selfTargetedSuggestionListProvider(
            agentId,
          ).overrideWith((ref) => list),
          goalChangeSetConfirmationServiceProvider.overrideWithValue(service),
          updateNotificationsProvider.overrideWithValue(notifications),
          domainLoggerProvider.overrideWithValue(logger),
          goalHabitMatchesProvider.overrideWith((ref, asked) async => matches),
          medicationsSupportedProvider.overrideWith((ref) async => false),
        ],
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets("a habit check-off is a row in the task card's grammar: its "
      "kind, then the day in the reader's words, never the wire names", (
    tester,
  ) async {
    await pump(tester, makeTestSuggestionList([saturday, friday]));

    expect(find.byType(ProposalsSection), findsOneWidget);
    expect(find.byType(ProposalRow), findsNWidgets(2));
    expect(find.text(saturdayRow), findsOneWidget);
    expect(find.text(fridayRow), findsOneWidget);
    expect(find.text('Confirm all'), findsOneWidget);
    expect(find.textContaining('propose_goal_habit_done'), findsNothing);
    expect(find.textContaining('2026-08-15'), findsNothing);
  });

  group('a proposed habit', () {
    ChangeSetEntity habit(String title) => makeTestChangeSet(
      id: 'set-$title',
      agentId: agentId,
      taskId: agentId,
      items: [
        ChangeItem(
          toolName: GoalAgentToolNames.proposeGoalHabit,
          args: {'title': title, 'perWeek': 7},
          humanSummary: 'Habit: $title',
        ),
      ],
    );
    final similar = [
      GoalHabitMatch(
        habit: goalTestHabit('review', 'Review a pull request'),
        sameName: false,
      ),
    ];
    late List<Map<String, Object?>?> confirmed;

    setUp(() {
      confirmed = [];
      when(
        () => service.confirmItem(
          any(),
          any(),
          choices: any(named: 'choices'),
        ),
      ).thenAnswer((invocation) async {
        confirmed.add(
          invocation.namedArguments[#choices] as Map<String, Object?>?,
        );
        return const ToolExecutionResult(success: true, output: 'Done');
      });
    });

    Future<void> tapKey(WidgetTester tester, String key) async {
      final target = find.byKey(ValueKey(key));
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Finder confirm() => find.bySemanticsLabel('Confirm');

    // The sheet is taller than the default view.
    void tall(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('is a row with its count, accepted as it stands with ✓', (
      tester,
    ) async {
      tall(tester);
      await pump(tester, makeTestSuggestionList([habit('Open a PR')]));
      expect(find.text('Habit · Open a PR · Every day'), findsOneWidget);

      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(confirmed, [null]);
    });

    testWidgets('can be changed first, and what the user left is what is '
        'confirmed', (tester) async {
      tall(tester);
      await pump(tester, makeTestSuggestionList([habit('Open a PR')]));
      await tapKey(tester, 'goal-habit-review');
      await tapKey(tester, 'goal-habit-less');
      await tapKey(tester, 'goal-habit-save');

      expect(confirmed.single, containsPair('perWeek', 6));
      expect(confirmed.single, containsPair('asNew', true));
    });

    testWidgets('of the same name as one the user has says so, and is '
        'accepted without a question', (tester) async {
      tall(tester);
      await pump(
        tester,
        makeTestSuggestionList([habit('Open a PR')]),
        matches: [
          GoalHabitMatch(
            habit: goalTestHabit('pr', 'Open a PR'),
            sameName: true,
          ),
        ],
      );
      expect(find.text('Already in your habits'), findsOneWidget);

      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(confirmed, [null]);
    });

    testWidgets('much like one the user has names it, and ✓ asks which it is '
        'before anything is made', (tester) async {
      tall(tester);
      await pump(
        tester,
        makeTestSuggestionList([habit('Pull request')]),
        matches: similar,
      );
      expect(
        find.text('You may already have it: Review a pull request'),
        findsOneWidget,
      );

      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(confirmed, isEmpty);
      await tapKey(tester, 'goal-habit-match-review');
      await tapKey(tester, 'goal-habit-save');
      expect(confirmed.single, containsPair('habitId', 'review'));
    });

    testWidgets('closing its sheet leaves it waiting, and Confirm all leaves '
        'one that needs a choice', (tester) async {
      tall(tester);
      await pump(
        tester,
        makeTestSuggestionList([habit('Pull request'), saturday]),
        matches: similar,
      );
      await tester.tap(confirm().first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(confirmed, isEmpty);

      await tester.tap(find.text('Confirm all'));
      await tester.pumpAndSettle();
      verify(
        () => service.confirmItem(saturday, 0, choices: any(named: 'choices')),
      ).called(1);
      expect(confirmed, hasLength(1));
      expect(find.textContaining('Pull request ·'), findsOneWidget);
    });
  });

  testWidgets('nothing proposed, no section and no height', (tester) async {
    await pump(tester, const UnifiedSuggestionList.empty());

    expect(find.byType(ProposalsSection), findsNothing);
    expect(tester.getSize(find.byType(GoalSuggestionsBand)).height, 0);
  });

  testWidgets('✓ confirms through the goal confirmation service, and only '
      'the row that was tapped', (tester) async {
    when(() => service.confirmItem(any(), any())).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'Done'),
    );
    await pump(tester, makeTestSuggestionList([saturday, friday]));

    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text(fridayRow),
          matching: find.byType(ProposalRow),
        ),
        matching: find.byIcon(LottiIcons.confirm),
      ),
    );
    await tester.pumpAndSettle();

    verify(() => service.confirmItem(friday, 0)).called(1);
    verifyNever(() => service.confirmItem(saturday, any()));
    verifyNever(() => service.rejectItem(any(), any()));
  });

  testWidgets('✕ dismisses through the goal confirmation service and marks '
      'nothing done', (tester) async {
    when(() => service.rejectItem(any(), any())).thenAnswer((_) async => true);
    await pump(tester, makeTestSuggestionList([saturday]));

    await tester.tap(find.byIcon(LottiIcons.close).first);
    await tester.pumpAndSettle();

    verify(() => service.rejectItem(saturday, 0)).called(1);
    verifyNever(() => service.confirmItem(any(), any()));
  });

  testWidgets('Confirm all confirms every open row in turn and refreshes '
      'the goal once', (tester) async {
    when(() => service.confirmItem(any(), any())).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'Done'),
    );
    await pump(tester, makeTestSuggestionList([saturday, friday]));

    await tester.tap(find.text('Confirm all'));
    await tester.pumpAndSettle();

    verifyInOrder([
      () => service.confirmItem(saturday, 0),
      () => service.confirmItem(friday, 0),
    ]);
    verify(() => notifications.notify({agentId})).called(1);
    expect(find.text('Failed to apply change'), findsNothing);
  });

  testWidgets('a row Confirm all could not apply stays for another try', (
    tester,
  ) async {
    when(() => service.confirmItem(saturday, 0)).thenAnswer(
      (_) async => const ToolExecutionResult(
        success: false,
        output: 'Error',
        errorMessage: 'Habit completion failed',
      ),
    );
    when(() => service.confirmItem(friday, 0)).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'Done'),
    );
    await pump(tester, makeTestSuggestionList([saturday, friday]));

    await tester.tap(find.text('Confirm all'));
    await tester.pumpAndSettle();

    // Said, as the row's own ✓ says it: the write answered a failure
    // without throwing.
    expect(find.text('Failed to apply change'), findsOneWidget);
    // The provider still lists both (nothing re-read here): the failed row
    // is back in reach with its own buttons.
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(saturdayRow),
          matching: find.byType(ProposalRow),
        ),
        matching: find.byIcon(LottiIcons.confirm),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a Confirm all that throws says so, logs it, and hands the '
      'rows back', (tester) async {
    when(
      () => service.confirmItem(saturday, 0),
    ).thenThrow(StateError('store write failed'));
    await pump(tester, makeTestSuggestionList([saturday, friday]));

    await tester.tap(find.text('Confirm all'));
    await tester.pumpAndSettle();

    expect(find.text('Failed to apply change'), findsOneWidget);
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        any(that: isA<StateError>()),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'GoalSuggestionsBand',
        message: 'confirmAll failed',
      ),
    ).called(1);
    verify(() => notifications.notify({agentId})).called(1);
    expect(find.byIcon(LottiIcons.confirm), findsNWidgets(2));
  });

  testWidgets('what was decided shows only with the full read', (tester) async {
    final list = UnifiedSuggestionList(
      open: const [],
      activity: [
        makeLedgerEntry(
          toolName: 'propose_goal_habit_done',
          args: const {
            'habitId': 'habit-stretch',
            'day': '2026-08-13',
            'title': 'Stretch on the ice shelf',
          },
          humanSummary: 'Mark done: Stretch on the ice shelf on 2026-08-13',
          status: ChangeItemStatus.confirmed,
        ),
      ],
    );

    await pump(tester, list);
    expect(find.byType(ProposalHistorySection), findsNothing);

    await pump(tester, list, showHistory: true);
    expect(find.byType(ProposalHistorySection), findsOneWidget);
    // Folded until asked for, as on the task card.
    const decided = 'Mark done: Stretch on the ice shelf, Thursday, August 13';
    expect(find.textContaining(decided), findsNothing);

    await tester.tap(
      find
          .descendant(
            of: find.byType(ProposalHistorySection),
            matching: find.byType(MergeSemantics),
          )
          .first,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(decided), findsOneWidget);
  });
}
