import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposals_section_part.dart';
import 'package:lotti/features/ai/backfill/inference_backfill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_suggestions_band.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_utils.dart';
import '../../../agents/ui/ai_summary_card/test_bench.dart'
    show RecordingBackfillDismissals, RecordingBackfillQueue, backfillOverrides;

void main() {
  const eventId = 'event-1';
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

  PendingSuggestion proposal(String setId, ChangeItem item) {
    final set = makeTestChangeSet(id: setId, taskId: eventId, items: [item]);
    return PendingSuggestion(
      changeSet: set,
      itemIndex: 0,
      item: item,
      fingerprint: ChangeItem.fingerprint(item),
    );
  }

  final pip = proposal(
    'set-pip',
    const ChangeItem(
      toolName: EventAgentToolNames.suggestPerson,
      args: {
        'personId': 'pip',
        'personName': 'Pip Penguin',
        'mention': 'Pip brought the sardines',
      },
      humanSummary: 'Add Pip Penguin to the event',
    ),
  );
  final album = proposal(
    'set-album',
    const ChangeItem(
      toolName: EventAgentToolNames.suggestFollowUpTask,
      args: {'title': 'Share the album', 'notes': 'Everyone asked for photos'},
      humanSummary: 'Follow-up task: Share the album',
    ),
  );

  Future<void> pump(
    WidgetTester tester,
    UnifiedSuggestionList list, {
    bool showHistory = false,
    List<Override> extra = const [],
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        SingleChildScrollView(
          child: EventSuggestionsBand(
            eventId: eventId,
            showHistory: showHistory,
          ),
        ),
        overrides: <Override>[
          eventSuggestionListProvider(eventId).overrideWith((ref) => list),
          eventChangeSetConfirmationServiceProvider.overrideWithValue(service),
          updateNotificationsProvider.overrideWithValue(notifications),
          domainLoggerProvider.overrideWithValue(logger),
          ...extra,
        ],
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets("rows are the task card's, saying what and why", (tester) async {
    await pump(
      tester,
      UnifiedSuggestionList(open: [pip, album], activity: const []),
    );

    expect(find.byType(ProposalsSection), findsOneWidget);
    expect(find.byType(ProposalRow), findsNWidgets(2));
    // The kind, then the sentence in the reader's language — never
    // "Add · Add …" — then what it came from.
    expect(find.text('Add · Pip Penguin was there'), findsOneWidget);
    expect(find.text('“Pip brought the sardines”'), findsOneWidget);
    expect(find.text('Everyone asked for photos'), findsOneWidget);
    // Never the wire tool ids.
    expect(find.text(EventAgentToolNames.suggestPerson), findsNothing);
    expect(find.text(EventAgentToolNames.suggestFollowUpTask), findsNothing);
  });

  testWidgets('a suggested note is read in full before it is confirmed', (
    tester,
  ) async {
    const note =
        'We skated on the frozen lake until dusk. Pip brought the sardines '
        'and Skua timed the laps.';
    final row = proposal(
      'set-note',
      const ChangeItem(
        toolName: EventAgentToolNames.suggestNote,
        args: {'text': '  $note  '},
        humanSummary: 'Add a note: $note',
      ),
    );
    when(
      () => service.confirmItem(row.changeSet, 0),
    ).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'ok'),
    );

    await pump(tester, UnifiedSuggestionList(open: [row], activity: const []));

    // Its own kind and what confirming does, then the note itself — the
    // user's own words once confirmed, so never cut to a line.
    expect(find.text('Note · Add this note to the event'), findsOneWidget);
    final words = tester.widget<FoldedWords>(find.byType(FoldedWords));
    expect(words.words, note);
    expect(find.textContaining('Skua timed the laps'), findsOneWidget);

    await tester.tap(find.byIcon(LottiIcons.confirm));
    await tester.pump();

    verify(() => service.confirmItem(row.changeSet, 0)).called(1);
  });

  testWidgets('a suggested time shows what it rests on, and changes nothing '
      'until it is confirmed', (tester) async {
    const why =
        'From your first to your last photo on Saturday. When it really '
        'began and ended is uncertain.';
    final row = proposal(
      'set-time',
      const ChangeItem(
        toolName: EventAgentToolNames.suggestEventDuration,
        args: {
          'startTime': '2020-12-19T15:00:00.000',
          'endTime': '2020-12-19T18:15:00.000',
          'rationale': why,
        },
        humanSummary: 'x',
      ),
    );
    when(() => service.confirmItem(row.changeSet, 0)).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'ok'),
    );

    await pump(tester, UnifiedSuggestionList(open: [row], activity: const []));

    expect(find.textContaining("Set the event's time to"), findsOneWidget);
    expect(tester.widget<FoldedWords>(find.byType(FoldedWords)).words, why);
    verifyNever(() => service.confirmItem(any(), any()));

    await tester.tap(find.byIcon(LottiIcons.confirm));
    await tester.pump();

    verify(() => service.confirmItem(row.changeSet, 0)).called(1);
  });

  testWidgets('nothing proposed, no section', (tester) async {
    await pump(tester, const UnifiedSuggestionList.empty());

    expect(find.byType(ProposalsSection), findsNothing);
    expect(find.byType(ProposalRow), findsNothing);
  });

  testWidgets('✓ confirms through the event confirmation service', (
    tester,
  ) async {
    when(() => service.confirmItem(any(), any())).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'Done'),
    );
    await pump(tester, UnifiedSuggestionList(open: [pip], activity: const []));

    await tester.tap(find.byIcon(LottiIcons.confirm).first);
    await tester.pumpAndSettle();

    verify(() => service.confirmItem(pip.changeSet, 0)).called(1);
    verify(() => notifications.notify({pip.changeSet.agentId})).called(1);
  });

  testWidgets('✕ dismisses through the event confirmation service', (
    tester,
  ) async {
    when(() => service.rejectItem(any(), any())).thenAnswer((_) async => true);
    await pump(tester, UnifiedSuggestionList(open: [pip], activity: const []));

    await tester.tap(find.byIcon(LottiIcons.close).first);
    await tester.pumpAndSettle();

    verify(() => service.rejectItem(pip.changeSet, 0)).called(1);
    verifyNever(() => service.confirmItem(any(), any()));
  });

  testWidgets('Confirm all confirms every open row in turn', (tester) async {
    when(() => service.confirmItem(any(), any())).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'Done'),
    );
    await pump(
      tester,
      UnifiedSuggestionList(open: [pip, album], activity: const []),
    );

    await tester.tap(find.text('Confirm all'));
    await tester.pumpAndSettle();

    verifyInOrder([
      () => service.confirmItem(pip.changeSet, 0),
      () => service.confirmItem(album.changeSet, 0),
    ]);
    verify(() => notifications.notify({pip.changeSet.agentId})).called(1);
  });

  testWidgets('a row Confirm all could not apply stays for another try', (
    tester,
  ) async {
    when(() => service.confirmItem(pip.changeSet, 0)).thenAnswer(
      (_) async => const ToolExecutionResult(
        success: false,
        output: 'Error',
        errorMessage: 'Person link failed',
      ),
    );
    when(() => service.confirmItem(album.changeSet, 0)).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'Done'),
    );
    await pump(
      tester,
      UnifiedSuggestionList(open: [pip, album], activity: const []),
    );

    await tester.tap(find.text('Confirm all'));
    await tester.pumpAndSettle();

    // The provider still lists both (nothing re-read here): the failed row
    // is back in reach, the confirmed one has left.
    expect(find.text('Add · Pip Penguin was there'), findsOneWidget);
  });

  testWidgets('a Confirm all that throws says so, logs it, and hands every '
      'row it did not confirm back', (tester) async {
    when(() => service.confirmItem(pip.changeSet, 0)).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'Done'),
    );
    when(
      () => service.confirmItem(album.changeSet, 0),
    ).thenThrow(StateError('store write failed'));
    await pump(
      tester,
      UnifiedSuggestionList(open: [pip, album], activity: const []),
    );

    await tester.tap(find.text('Confirm all'));
    await tester.pumpAndSettle();

    expect(find.text('Failed to apply change'), findsOneWidget);
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        any(that: isA<StateError>()),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'EventSuggestionsBand',
        message: 'confirmAll failed',
      ),
    ).called(1);
    verify(() => notifications.notify({pip.changeSet.agentId})).called(1);
    // Not stuck busy: the unconfirmed row has its own buttons back.
    final unconfirmed = find.ancestor(
      of: find.text('Everyone asked for photos'),
      matching: find.byType(ProposalRow),
    );
    expect(
      find.descendant(
        of: unconfirmed,
        matching: find.byIcon(LottiIcons.confirm),
      ),
      findsOneWidget,
    );
  });

  group('a photo whose image analysis never ran', () {
    final photo = PendingSuggestion.backfill(
      candidate: InferenceBackfillCandidate(
        entryId: 'photo-1',
        kind: InferenceBackfillKind.imageAnalysis,
        capturedAt: DateTime(2024, 3, 15, 9, 30),
        createdAt: DateTime(2024, 3, 15, 9, 30),
      ),
      agentId: 'agent-1',
      taskId: eventId,
      inEvent: true,
    );
    late RecordingBackfillQueue queue;
    late RecordingBackfillDismissals dismissals;

    setUp(() {
      queue = RecordingBackfillQueue();
      dismissals = RecordingBackfillDismissals();
    });

    Future<void> pumpWith(WidgetTester tester, List<PendingSuggestion> open) =>
        pump(
          tester,
          UnifiedSuggestionList(open: open, activity: const []),
          extra: backfillOverrides(queue: queue, dismissals: dismissals),
        );

    testWidgets('is offered in the context of the event, and nothing runs '
        'while it is only shown', (tester) async {
      await pumpWith(tester, [photo]);

      expect(
        find.textContaining('Run image analysis in event context'),
        findsOneWidget,
      );
      expect(find.textContaining('task context'), findsNothing);
      expect(queue.queued, isEmpty);
    });

    testWidgets('✓ queues its analysis, framed by the event, not through the '
        'change-set service', (tester) async {
      await pumpWith(tester, [photo]);

      await tester.tap(find.byIcon(LottiIcons.confirm).first);
      await tester.pumpAndSettle();

      expect(queue.queued.single.subjectId, eventId);
      expect(queue.queued.single.candidate.entryId, 'photo-1');
      verifyNever(() => service.confirmItem(any(), any()));
    });

    // The fixed list stands for a run that failed during the row's exit:
    // the provider lists the photo again, so the row must be back in reach.
    testWidgets('comes back when its run fails, however soon', (tester) async {
      await pumpWith(tester, [photo]);

      await tester.tap(find.byIcon(LottiIcons.confirm).first);
      await tester.pumpAndSettle();

      expect(queue.queued, hasLength(1));
      expect(
        find.textContaining('Run image analysis in event context'),
        findsOneWidget,
      );

      // Back as a fresh row, not the one that left: it can run again.
      await tester.tap(find.byIcon(LottiIcons.confirm).first);
      await tester.pumpAndSettle();
      expect(queue.queued, hasLength(2));
    });

    testWidgets('comes back after Confirm all when its run fails', (
      tester,
    ) async {
      when(() => service.confirmItem(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: 'Done'),
      );
      await pumpWith(tester, [pip, photo]);

      await tester.tap(find.text('Confirm all'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Run image analysis in event context'),
        findsOneWidget,
      );
      expect(queue.queued, hasLength(1));
      await tester.tap(find.byIcon(LottiIcons.confirm).last);
      await tester.pumpAndSettle();
      expect(queue.queued, hasLength(2));
    });

    testWidgets('✕ hides it on this device', (tester) async {
      await pumpWith(tester, [photo]);

      await tester.tap(find.byIcon(LottiIcons.close).first);
      await tester.pumpAndSettle();

      expect(dismissals.dismissed.single.entryId, 'photo-1');
      expect(queue.queued, isEmpty);
      verifyNever(() => service.rejectItem(any(), any()));
    });

    testWidgets('Confirm all queues it beside applying the proposals', (
      tester,
    ) async {
      when(() => service.confirmItem(any(), any())).thenAnswer(
        (_) async => const ToolExecutionResult(success: true, output: 'Done'),
      );
      await pumpWith(tester, [pip, photo]);

      await tester.tap(find.text('Confirm all'));
      await tester.pumpAndSettle();

      verify(() => service.confirmItem(pip.changeSet, 0)).called(1);
      verifyNever(() => service.confirmItem(photo.changeSet, any()));
      expect(queue.queued.single.candidate.entryId, 'photo-1');
    });
  });

  group('history', () {
    final resolved = makeLedgerEntry(
      changeSetId: 'set-old',
      toolName: EventAgentToolNames.suggestPerson,
      args: const {'personId': 'rocko', 'personName': 'Rocko'},
      humanSummary: 'Add Rocko to the event',
      status: ChangeItemStatus.confirmed,
    );

    testWidgets('shows with the full recap', (tester) async {
      await pump(
        tester,
        UnifiedSuggestionList(open: const [], activity: [resolved]),
        showHistory: true,
      );

      expect(find.byType(ProposalHistorySection), findsOneWidget);
      expect(find.textContaining('Rocko was there'), findsNothing);

      await tester.tap(
        find
            .descendant(
              of: find.byType(ProposalHistorySection),
              matching: find.byType(MergeSemantics),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Rocko was there'), findsOneWidget);
    });

    testWidgets('stays out of the collapsed card', (tester) async {
      await pump(
        tester,
        UnifiedSuggestionList(open: const [], activity: [resolved]),
      );

      expect(find.byType(ProposalHistorySection), findsNothing);
    });
  });
}
