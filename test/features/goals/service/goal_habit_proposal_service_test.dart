import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_habit_proposal_service.dart';
import 'package:lotti/features/goals/service/goal_spec_revision_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/entity_factories.dart';
import '../helpers/goal_habit_fixtures.dart';

/// Against a real journal: what is asserted is what is stored.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  const agentId = 'goal-1';
  final now = DateTime(2026, 12, 23, 14);
  final store = RealJournalPersistence();
  late MockGoalSpecRevisionService revisions;
  late GoalHabitProposalService service;

  setUp(() async {
    await store.setUp();
    revisions = MockGoalSpecRevisionService();
    when(
      () => revisions.linkHabit(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        perWeek: any(named: 'perWeek'),
        rationale: any(named: 'rationale'),
      ),
    ).thenAnswer((_) async => null);
    final agents = MockAgentRepository();
    when(
      () => agents.getEntity(agentId),
    ).thenAnswer((_) async => makeTestIdentity(agentId: agentId));
    service = GoalHabitProposalService(
      journalDb: store.journalDb,
      persistence: store.persistenceLogic,
      revisions: revisions,
      completions: GoalHabitCompletionService(
        agentRepository: agents,
        journalDb: store.journalDb,
        persistenceLogic: store.persistenceLogic,
        orchestrator: MockWakeOrchestrator(),
      ),
    );
  });

  tearDown(store.tearDown);

  Future<T> at<T>(Future<T> Function() run) => withClock(Clock.fixed(now), run);

  Future<void> have(HabitDefinition habit) =>
      store.journalDb.upsertHabitDefinition(habit);

  Future<Map<DateTime, HabitCompletionType?>> days(String habitId) async => {
    for (final entry
        in await store.journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
          habitId: habitId,
          rangeStart: DateTime(2026),
          rangeEnd: DateTime(2027),
        ))
      GoalWindow.dayUtc(entry.meta.dateFrom):
          (entry as HabitCompletionEntry).data.completionType,
  };

  Future<void> record(String habitId, DateTime day, HabitCompletionType type) =>
      store.persistenceLogic.createHabitCompletionEntry(
        data: HabitCompletionData(
          habitId: habitId,
          dateFrom: day,
          dateTo: day,
          completionType: type,
        ),
        habitDefinition: null,
      );

  final twoDays = [DateTime(2026, 12, 21), DateTime(2026, 12, 22)];

  Future<GoalHabitApplied> apply(GoalHabitProposal proposal) => at(
    () => service.apply(
      agentId: agentId,
      proposal: proposal,
      newHabitId: 'new-habit',
      categoryId: 'work',
      private: true,
    ),
  );

  test('an accepted new habit is one habit with its days, however often it '
      'is accepted', () async {
    final proposal = GoalHabitProposal(
      title: 'Publish a PR',
      perWeek: 7,
      days: twoDays,
    );

    final first = await apply(proposal);
    final second = await apply(proposal);

    expect((first.habitId, first.daysAdded), ('new-habit', 2));
    expect((second.habitId, second.daysAdded), ('new-habit', 0));
    final habit =
        (await store.journalDb.getAllHabitDefinitionsAllPrivate()).single;
    expect(habit.name, 'Publish a PR');
    expect((habit.categoryId, habit.private), ('work', true));
    expect(await days('new-habit'), {
      DateTime.utc(2026, 12, 21): HabitCompletionType.success,
      DateTime.utc(2026, 12, 22): HabitCompletionType.success,
    });
    verify(
      () => revisions.linkHabit(
        agentId: agentId,
        habitId: 'new-habit',
        perWeek: 7,
        rationale: any(named: 'rationale'),
      ),
    ).called(2);
  });

  test('a habit the user has is counted, not made again, and a day with an '
      'outcome keeps it', () async {
    await have(goalTestHabit('pr', 'Daily PR'));
    await at(
      () => record('pr', DateTime(2026, 12, 21, 9), HabitCompletionType.skip),
    );

    final applied = await apply(
      GoalHabitProposal(
        title: 'Publish a PR',
        habitId: 'pr',
        perWeek: 7,
        days: twoDays,
      ),
    );

    expect((applied.habitId, applied.daysAdded), ('pr', 1));
    final habit =
        (await store.journalDb.getAllHabitDefinitionsAllPrivate()).single;
    expect(habit.name, 'Daily PR');
    expect(await days('pr'), {
      DateTime.utc(2026, 12, 21): HabitCompletionType.skip,
      DateTime.utc(2026, 12, 22): HabitCompletionType.success,
    });
  });

  test('a rule chosen on the proposal is set on the habit, and a proposal '
      'without one leaves the rule alone', () async {
    const rule = AutoCompleteRule.health(dataType: 'Medication.a', minimum: 1);
    await have(goalTestHabit('tablet', 'Evening tablet'));

    await apply(
      const GoalHabitProposal(
        title: 'Evening tablet',
        habitId: 'tablet',
        perWeek: 7,
        isMedicine: true,
        checkedBy: rule,
      ),
    );
    await apply(
      const GoalHabitProposal(
        title: 'Evening tablet',
        habitId: 'tablet',
        perWeek: 7,
      ),
    );

    final habit = (await store.journalDb.getHabitById('tablet'))!;
    expect(habit.autoCompleteRule, rule);
    expect(habit.isMedicine, isTrue);
  });

  test('a habit is marked as a medicine without a rule, and keeps the '
      'mark', () async {
    await have(goalTestHabit('tablet', 'Evening tablet'));
    for (final (proposed, marked) in [
      (false, false),
      (true, true),
      (false, true),
    ]) {
      await apply(
        GoalHabitProposal(
          title: 'Evening tablet',
          habitId: 'tablet',
          perWeek: 7,
          isMedicine: proposed,
        ),
      );
      final habit = await store.journalDb.getHabitById('tablet');
      expect(habit!.isMedicine, marked);
    }
  });

  test('a picked habit that is gone writes nothing and can be tried '
      'again', () async {
    final applied = await apply(
      const GoalHabitProposal(title: 'Run', habitId: 'gone', perWeek: 3),
    );

    expect(applied.habitId, isNull);
    expect(applied.retryable, isTrue);
    expect(await store.journalDb.getAllHabitDefinitions(), isEmpty);
  });

  test('a goal that refuses the habit gets no days', () async {
    when(
      () => revisions.linkHabit(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        perWeek: any(named: 'perWeek'),
        rationale: any(named: 'rationale'),
      ),
    ).thenAnswer((_) async => const GoalSpecRevisionRefused('not active'));

    final applied = await apply(
      GoalHabitProposal(title: 'Run', perWeek: 3, days: twoDays),
    );

    expect(applied.refusal, 'not active');
    expect(applied.retryable, isFalse);
    expect(await days('new-habit'), isEmpty);
  });

  test('matches carry how often the habit was done lately, and the same '
      'name is taken as the same habit', () async {
    await have(goalTestHabit('pr', 'Daily PR'));
    await have(goalTestHabit('review', 'Review a PR'));
    await at(() async {
      await record(
        'pr',
        DateTime(2026, 12, 22, 9),
        HabitCompletionType.success,
      );
      await record('pr', DateTime(2026, 12, 21, 9), HabitCompletionType.fail);
      await record('pr', DateTime(2026, 10, 1, 9), HabitCompletionType.success);
    });

    final matches = await at(
      () => service.matches('PR daily', searchWords: const ['PR']),
    );

    expect(
      [for (final m in matches) (m.habit.id, m.sameName, m.doneLately)],
      [('pr', true, 1), ('review', false, 0)],
    );
    final resolved = await at(
      () => service.resolved(const GoalHabitProposal(title: 'PR daily')),
    );
    final offered = await at(
      () => service.resolved(const GoalHabitProposal(title: 'Open a PR')),
    );
    expect(resolved.habitId, 'pr');
    expect(offered.habitId, isNull);
  });

  test('a habit already picked comes first whatever its name', () async {
    await have(goalTestHabit('pr', 'Daily PR'));
    await have(goalTestHabit('ship', 'Ship it'));

    final matches = await at(() => service.matches('PR', habitId: 'ship'));

    expect([for (final match in matches) match.habit.id], ['ship', 'pr']);
  });

  test('only habits the user named are told to the model, and never a '
      'private one or a medicine', () async {
    await have(goalTestHabit('pr', 'Daily PR'));
    await have(goalTestHabit('krill', 'Krill oil', isMedicine: true));
    await have(goalTestHabit('diary', 'Secret diary', private: true));
    await have(goalTestHabit('swim', 'Swim lengths'));

    final told = await at(
      () => service.spokenOf(
        'I open a daily PR, take my krill oil and keep a secret diary.',
      ),
    );

    expect([for (final habit in told) habit.name], ['Daily PR']);
  });

  test('a day counts as done by its newest outcome', () async {
    await have(goalTestHabit('pr', 'Daily PR'));
    // Saved one after the other: what was done last is what stands.
    await withClock(
      Clock.fixed(DateTime(2026, 12, 22, 10)),
      () =>
          record('pr', DateTime(2026, 12, 22, 9), HabitCompletionType.success),
    );
    await withClock(
      Clock.fixed(DateTime(2026, 12, 22, 11)),
      () => record('pr', DateTime(2026, 12, 22, 8), HabitCompletionType.fail),
    );

    final matches = await at(() => service.matches('Daily PR'));
    expect(matches.single.doneLately, 0);
  });

  test('a day that could not be saved is not passed over', () async {
    final completions = MockGoalHabitCompletionService();
    when(
      () => completions.canRecord(
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => completions.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.failed);
    final failing = GoalHabitProposalService(
      journalDb: store.journalDb,
      persistence: store.persistenceLogic,
      revisions: revisions,
      completions: completions,
    );

    await expectLater(
      failing.backfill(agentId: agentId, habitId: 'pr', days: twoDays),
      throwsStateError,
    );
  });
}
