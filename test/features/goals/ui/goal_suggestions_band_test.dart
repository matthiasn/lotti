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
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/ui/goal_suggestions_band.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_utils.dart';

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
