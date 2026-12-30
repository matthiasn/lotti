import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_proposal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_plan_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_get_it.dart';
import '../../../../mocks/mocks.dart';
import '../../test_utils.dart';
import '../pages/day_page_test_helpers.dart';

final _day = DateTime(2026, 6, 8);

const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '3366CC');

DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 6, 8, hour, minute);

PlanDiffChange _add(
  int index,
  String title,
  DateTime start,
  DateTime end, {
  bool removed = false,
  bool timeSuggested = true,
  PlanDiffChangeDecision decision = PlanDiffChangeDecision.pending,
}) => PlanDiffChange(
  id: 'c$index',
  itemIndex: index,
  kind: PlanDiffChangeKind.added,
  title: title,
  taskId: 'task-$title',
  category: _category,
  reason: '',
  toStart: start,
  toEnd: end,
  removed: removed,
  timeSuggested: timeSuggested,
  decision: decision,
);

/// A drafted day: Feed 9–10, Ice 10–11, then nothing until Walk 12–12:30.
PlanDiff _draft({
  bool removed = false,
  PlanDiffChangeDecision decision = PlanDiffChangeDecision.pending,
  bool replaced = false,
  bool canUndo = false,
  int leftOpenCount = 0,
  DraftPlan? plan,
}) => PlanDiff(
  id: 'plan_draft:1',
  isDraft: true,
  replaced: replaced,
  canUndo: canUndo,
  leftOpenCount: leftOpenCount,
  currentPlan: plan ?? DraftPlan.emptyForDay(_day),
  changes: [
    // Stored out of order: the card goes by the clock.
    _add(0, 'Walk', _at(12), _at(12, 30), decision: decision),
    _add(
      1,
      'Feed',
      _at(9),
      _at(10),
      timeSuggested: false,
      decision: decision,
    ),
    _add(2, 'Ice', _at(10), _at(11), removed: removed, decision: decision),
  ],
);

void main() {
  late RecordingDayAgent agent;
  late MockEveningPlanPrompts prompts;
  late PlanDiff diff;
  late AppLocalizations messages;

  setUp(() {
    agent = RecordingDayAgent();
    prompts = MockEveningPlanPrompts();
    when(() => prompts.onDayPlanned(any())).thenAnswer((_) async {});
  });

  Task due(String id, {int? minutes, String? categoryId = 'c'}) => Task(
    meta: Metadata(
      id: id,
      createdAt: _day,
      updatedAt: _day,
      dateFrom: _day,
      dateTo: _day,
      categoryId: categoryId,
    ),
    data: TaskData(
      title: id,
      status: TaskStatus.open(id: 's', createdAt: _day, utcOffset: 0),
      dateFrom: _day,
      dateTo: _day,
      statusHistory: const [],
      due: _day,
      estimate: minutes == null ? null : Duration(minutes: minutes),
    ),
  );

  /// Pumps the card a reply carries for [diff], read again after each write
  /// as the stored change set would be.
  Future<void> pump(
    WidgetTester tester,
    PlanDiff shown, {
    List<Task> dueTasks = const [],
    bool use24Hour = true,
    double textScale = 1,
    double width = 420,
    List<Override> overrides = const [],
  }) async {
    diff = shown;
    await tester.pumpWidget(
      wrapDayPage(
        Scaffold(
          body: SingleChildScrollView(
            child: DayChatProposal(day: _day, proposalId: shown.id),
          ),
        ),
        mediaQueryData: MediaQueryData(
          size: Size(width, 900),
          alwaysUse24HourFormat: use24Hour,
          textScaler: TextScaler.linear(textScale),
        ),
        overrides: [
          dayAgentProvider.overrideWithValue(agent),
          eveningPlanPromptsProvider.overrideWithValue(prompts),
          planDiffProvider.overrideWith((ref, key) async => diff),
          pendingPlanDiffsProvider.overrideWith((ref, day) async => [diff]),
          currentDraftPlanProvider.overrideWith((ref, day) async => null),
          dayOpenDueTasksProvider.overrideWith((ref, day) async => dueTasks),
          ...overrides,
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    messages = tester.element(find.byType(DayPlanCard)).messages;
  }

  /// The day's morning, so a free stretch is still ahead.
  Future<void> inTheMorning(Future<void> Function() body) =>
      withClock(Clock.fixed(_at(8)), body);

  DesignSystemButton button(WidgetTester tester, String label) =>
      tester.widget(find.widgetWithText(DesignSystemButton, label));

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a drafted day lists its blocks by the clock, says which times '
      'were suggested and that nothing is saved', (tester) async {
    await inTheMorning(() async {
      await pump(tester, _draft());

      expect(find.text(messages.dailyOsPlanCardToday), findsOneWidget);
      expect(find.text(messages.dailyOsPlanCardNotSaved), findsOneWidget);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Feed'), lessThan(top('Ice')));
      expect(top('Ice'), lessThan(top('Walk')));
      expect(find.text('09:00–10:00'), findsOneWidget);
      // The user asked for Feed at nine; the planner chose the others.
      expect(
        find.text(messages.dailyOsPlanCardTimeSuggested),
        findsNWidgets(2),
      );
      expect(find.text(messages.dailyOsPlanCardSaveBlocks(3)), findsOneWidget);
      expect(agent.diffWrites, isEmpty);
    });
  });

  testWidgets('leaving reads as its start alone, on the card and as a buffer '
      'on the day', (tester) async {
    final leaving = PlanDiffChange(
      id: 'leaving',
      itemIndex: 0,
      kind: PlanDiffChangeKind.added,
      title: 'Leaving',
      category: _category,
      reason: '',
      buffer: true,
      toStart: _at(18),
      toEnd: _at(24),
    );
    await pump(
      tester,
      PlanDiff(
        id: 'plan_draft:1',
        isDraft: true,
        currentPlan: DraftPlan.emptyForDay(_day),
        changes: [leaving],
      ),
    );
    expect(find.text('From 18:00'), findsOneWidget);
    expect(leaving.proposedBlock!.isLeaving, isTrue);
  });

  testWidgets('a day still ahead is named in the title', (tester) async {
    await withClock(Clock.fixed(DateTime(2026, 6, 7, 20)), () async {
      await pump(tester, _draft());

      expect(find.text(messages.dailyOsPlanCardToday), findsNothing);
      expect(
        find.text(messages.dailyOsPlanCardDay('Mon, Jun 8')),
        findsOneWidget,
      );
    });
  });

  testWidgets('a row is taken off and put back; saving counts the rest', (
    tester,
  ) async {
    await inTheMorning(() async {
      await pump(tester, _draft());

      diff = _draft(removed: true);
      await tester.tap(find.byKey(const ValueKey('plan_card_remove_c2')));
      await tester.pump();
      await tester.pump();

      expect(agent.diffWrites.single, (
        action: 'remove',
        diffId: 'plan_draft:1',
        about: 'c2',
      ));
      // It stays where it was, struck, so it can come back.
      expect(
        tester.widget<Text>(find.text('Ice')).style?.decoration,
        TextDecoration.lineThrough,
      );
      expect(find.text(messages.dailyOsPlanCardSaveBlocks(2)), findsOneWidget);

      diff = _draft();
      await tap(tester, messages.dailyOsPlanCardPutBack);
      expect(agent.diffWrites.last.action, 'put back');
      expect(find.text(messages.dailyOsPlanCardSaveBlocks(3)), findsOneWidget);
    });
  });

  testWidgets('due tasks without a slot are named and counted, and saving '
      'leaves exactly them open', (tester) async {
    await inTheMorning(() async {
      await pump(
        tester,
        _draft(
          plan: DraftPlan(
            dayDate: _day,
            blocks: const [],
            bands: const [],
            capacityMinutes: 480,
            scheduledMinutes: 0,
            leftOpenTaskIds: const ['settled'],
          ),
        ),
        dueTasks: [
          due('task-Feed'),
          due('settled'),
          due('Sardines'),
          due('Fish'),
          due('Nets'),
        ],
      );

      expect(find.text(messages.dailyOsPlanCardOpenDue(3)), findsOneWidget);
      expect(find.text('Sardines, Fish, +1'), findsOneWidget);

      await tap(tester, messages.dailyOsPlanCardSaveLeaveOpen(3, 3));
      expect(agent.diffWrites.single.action, 'save');
      expect(agent.diffWrites.single.about, ['Sardines', 'Fish', 'Nets']);
      verify(() => prompts.onDayPlanned(_day)).called(1);
    });
  });

  testWidgets('a due task whose block was taken off has no slot again', (
    tester,
  ) async {
    await inTheMorning(() async {
      await pump(tester, _draft(removed: true), dueTasks: [due('task-Ice')]);

      expect(find.text(messages.dailyOsPlanCardOpenDue(1)), findsOneWidget);
    });
  });

  testWidgets('the first free stretch is filled with a due task that fits', (
    tester,
  ) async {
    await inTheMorning(() async {
      await pump(
        tester,
        _draft(),
        dueTasks: [
          due('Sardines', minutes: 45),
          due('Migration', minutes: 90),
          due('Uncategorised', categoryId: null),
          due('Fish'),
        ],
      );

      await tap(tester, messages.dailyOsPlanCardFill('11:00–12:00'));
      expect(find.byKey(const ValueKey('plan_card_fill_Fish')), findsOneWidget);
      // Ninety minutes do not fit in an hour, and a block needs a category.
      expect(
        find.byKey(const ValueKey('plan_card_fill_Migration')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('plan_card_fill_Uncategorised')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('plan_card_fill_Sardines')));
      await tester.pump();
      await tester.pump();
      expect(agent.diffWrites.single.action, 'add');
      expect(agent.diffWrites.single.about, (
        taskId: 'Sardines',
        start: _at(11),
        end: _at(11, 45),
      ));
      // Picked: the choice folds away.
      expect(find.byKey(const ValueKey('plan_card_fill_Fish')), findsNothing);
    });
  });

  testWidgets('a free stretch is offered from now on, and not once it is '
      'past', (tester) async {
    final tasks = [due('Fish')];
    await withClock(Clock.fixed(_at(11, 20)), () async {
      await pump(tester, _draft(), dueTasks: tasks);
      expect(
        find.text(messages.dailyOsPlanCardFill('11:20–12:00')),
        findsOneWidget,
      );
    });
    await withClock(Clock.fixed(_at(11, 50)), () async {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, _draft(), dueTasks: tasks);
      expect(find.byType(DesignSystemButton), findsNWidgets(2));
    });
  });

  testWidgets('with every row taken off nothing can be saved, and the draft '
      'can be let go', (tester) async {
    await inTheMorning(() async {
      await pump(
        tester,
        PlanDiff(
          id: 'plan_draft:1',
          isDraft: true,
          currentPlan: DraftPlan.emptyForDay(_day),
          changes: [_add(0, 'Feed', _at(9), _at(10), removed: true)],
        ),
        dueTasks: [due('Fish')],
      );

      expect(
        button(tester, messages.dailyOsPlanCardNothing).onPressed,
        isNull,
      );
      expect(find.text(messages.dailyOsPlanCardKeep), findsNothing);
      expect(find.text(messages.dailyOsPlanCardOpenDue(1)), findsNothing);

      await tap(tester, messages.dailyOsPlanCardDiscard);
      expect(agent.diffWrites.single.action, 'discard');
      verifyNever(() => prompts.onDayPlanned(any()));
    });
  });

  testWidgets('Keep as draft folds the card and Review opens it again; the '
      'draft itself is untouched', (tester) async {
    await inTheMorning(() async {
      await pump(tester, _draft());

      await tap(tester, messages.dailyOsPlanCardKeep);
      expect(find.text(messages.dailyOsPlanCardKept), findsOneWidget);
      expect(find.text('Feed'), findsNothing);

      await tap(tester, messages.dailyOsPlanCardReview);
      expect(find.text('Feed'), findsOneWidget);
      expect(agent.diffWrites, isEmpty);
    });
  });

  testWidgets('a saved draft folds to what was saved and left open, with '
      'Undo while it can still be undone', (tester) async {
    await pump(
      tester,
      _draft(
        decision: PlanDiffChangeDecision.accepted,
        canUndo: true,
        leftOpenCount: 12,
      ),
    );

    expect(find.text(messages.dailyOsPlanCardSavedBlocks(3)), findsOneWidget);
    expect(find.text(messages.dailyOsPlanCardLeftOpen(12)), findsOneWidget);
    expect(find.text('Feed'), findsNothing);

    await tap(tester, messages.designSystemUndoLabel);
    expect(agent.diffWrites.single.action, 'undo');

    await tester.pumpWidget(const SizedBox());
    await pump(tester, _draft(decision: PlanDiffChangeDecision.accepted));
    expect(find.text(messages.designSystemUndoLabel), findsNothing);
  });

  testWidgets('saved changes to a live plan are counted as changes', (
    tester,
  ) async {
    await pump(
      tester,
      PlanDiff(
        id: 'diff-1',
        currentPlan: DraftPlan.emptyForDay(_day),
        changes: [
          PlanDiffChange(
            id: 'c0',
            itemIndex: 0,
            kind: PlanDiffChangeKind.dropped,
            title: 'Standup',
            category: _category,
            reason: 'Cancelled.',
            fromStart: _at(9),
            fromEnd: _at(10),
            decision: PlanDiffChangeDecision.accepted,
          ),
        ],
      ),
    );
    expect(find.text(messages.dailyOsPlanCardSavedChanges(1)), findsOneWidget);
    expect(find.text(messages.dailyOsPlanCardSavedBlocks(1)), findsNothing);
  });

  testWidgets('a discarded draft and a replaced one each say so', (
    tester,
  ) async {
    await pump(tester, _draft(decision: PlanDiffChangeDecision.rejected));
    expect(find.text(messages.dailyOsPlanCardDiscarded), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pump(
      tester,
      _draft(decision: PlanDiffChangeDecision.rejected, replaced: true),
    );
    expect(find.text(messages.dailyOsPlanCardReplaced), findsOneWidget);
    expect(find.text(messages.dailyOsPlanCardDiscarded), findsNothing);
  });

  testWidgets('a change to a hidden private event names neither it nor why', (
    tester,
  ) async {
    await setUpTestGetIt();
    addTearDown(tearDownTestGetIt);
    await inTheMorning(() async {
      await pump(
        tester,
        PlanDiff(
          id: 'diff-1',
          currentPlan: DraftPlan.emptyForDay(_day),
          changes: [
            PlanDiffChange(
              id: 'c0',
              itemIndex: 0,
              kind: PlanDiffChangeKind.dropped,
              title: 'Ice walk',
              category: _category,
              reason: 'The ice walk is off.',
              eventId: 'event-1',
              fromStart: _at(9),
              fromEnd: _at(10),
            ),
            // Its block was taken off the day since.
            PlanDiffChange(
              id: 'c1',
              itemIndex: 1,
              kind: PlanDiffChangeKind.moved,
              title: 'Second ice walk',
              category: _category,
              reason: 'The ice walk moves.',
              blockId: 'gone',
              toStart: _at(11),
              toEnd: _at(12),
            ),
          ],
        ),
        overrides: [
          liveTaskMetadataProvider.overrideWith(
            (ref, id) async =>
                const LiveTaskMetadata(title: 'Ice walk', isPrivateEvent: true),
          ),
          configFlagProvider(
            privateFlag,
          ).overrideWith((ref) => Stream.value(false)),
        ],
      );
      await tester.pump();

      expect(find.text('Private entry'), findsOneWidget);
      expect(
        find.text(messages.conflictDetailEntryNotFoundTitle),
        findsOneWidget,
      );
      expect(
        find.byTooltip(messages.dailyOsPlanCardDiscardChange('Private entry')),
        findsOneWidget,
      );
      expect(
        find.textContaining(RegExp('ice walk', caseSensitive: false)),
        findsNothing,
      );
    });
  });

  testWidgets('changes to a live plan show the old time over the new one, '
      'what drops out and why, and never count due tasks', (tester) async {
    await inTheMorning(() async {
      await pump(
        tester,
        PlanDiff(
          id: 'diff-1',
          currentPlan: DraftPlan.emptyForDay(_day),
          changes: [
            PlanDiffChange(
              id: 'c0',
              itemIndex: 0,
              kind: PlanDiffChangeKind.moved,
              title: 'Sardines',
              category: _category,
              reason: 'Protect the review.',
              fromStart: _at(13),
              fromEnd: _at(14),
              toStart: _at(13, 30),
              toEnd: _at(14, 30),
            ),
            PlanDiffChange(
              id: 'c1',
              itemIndex: 1,
              kind: PlanDiffChangeKind.dropped,
              title: 'Standup',
              category: _category,
              reason: 'Cancelled.',
              fromStart: _at(9),
              fromEnd: _at(10),
            ),
          ],
        ),
        dueTasks: [due('Fish')],
      );

      TextDecoration? decoration(String text) =>
          tester.widget<Text>(find.text(text)).style?.decoration;
      expect(find.text(messages.dailyOsPlanCardChanges(2)), findsOneWidget);
      expect(decoration('13:00–14:00'), TextDecoration.lineThrough);
      expect(decoration('13:30–14:30'), isNull);
      expect(decoration('09:00–10:00'), TextDecoration.lineThrough);
      expect(find.text('Protect the review.'), findsOneWidget);
      expect(
        find.text('${messages.dailyOsNextRefineDiffDropped} · Cancelled.'),
        findsOneWidget,
      );
      expect(
        find.byTooltip(messages.dailyOsPlanCardDiscardChange('Standup')),
        findsOneWidget,
      );
      expect(find.text(messages.dailyOsPlanCardOpenDue(1)), findsNothing);

      await tap(tester, messages.dailyOsPlanCardSaveChanges(2));
      expect(agent.diffWrites.single.about, isEmpty);
    });
  });

  testWidgets('a second tap while one is saved does nothing, and a failed '
      'save says so and keeps the card', (tester) async {
    final gate = Completer<void>();
    agent = RecordingDayAgent(diffGate: gate.future);
    await inTheMorning(() async {
      await pump(tester, _draft());
      final save = messages.dailyOsPlanCardSaveBlocks(3);

      // Twice within one frame, before the button can turn itself off.
      await tester.tap(find.byType(DesignSystemButton).first);
      await tester.tap(find.byType(DesignSystemButton).first);
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey('plan_card_remove_c2')),
        warnIfMissed: false,
      );
      expect(agent.diffWrites, hasLength(1));

      gate.completeError(StateError('not saved'));
      await tester.pump();
      await tester.pump();

      expect(find.text(messages.changeSetConfirmError), findsOneWidget);
      expect(find.text(save), findsOneWidget);
      verifyNever(() => prompts.onDayPlanned(any()));
      await tester.pump(const Duration(seconds: 10));
    });
  });

  testWidgets('a narrow phone with large text and a 12-hour clock still '
      'fits', (tester) async {
    await inTheMorning(() async {
      await pump(
        tester,
        _draft(removed: true),
        dueTasks: [due('A due task with quite a long name of its own')],
        use24Hour: false,
        textScale: 2,
        width: 320,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('9:00–10:00 AM'), findsOneWidget);
    });
  });
}
