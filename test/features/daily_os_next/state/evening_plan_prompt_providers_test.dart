import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/logging_domains.dart';
import 'package:lotti/utils/daily_os_preferences_keys.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

final _ref = Provider<Ref>((ref) => ref);

GoalNudgeEntity _nudge(
  EveningPlanPromptKind kind, {
  required DateTime staleAt,
  NudgeStatus status = NudgeStatus.active,
  String day = '2024-03-16',
}) => AgentDomainEntity.goalNudge(
  id: 'evening_plan_nudge:$day:${kind.name}',
  agentId: dailyOsPlannerAgentId,
  status: status,
  brief: NudgeBrief(
    headline: 'Banner ${kind.name}',
    tone: NudgeTone.nudge,
    animation: NudgeBannerAnimation.steady,
  ),
  briefDigest: kind.name,
  createdAt: DateTime(2024, 3, 15, 20),
  updatedAt: DateTime(2024, 3, 15, 20),
  vectorClock: null,
  activatedAt: DateTime(2024, 3, 15, 20),
  staleAt: staleAt,
  provenance: {
    eveningPlanPromptKindKey: kind.name,
    eveningPlanPromptDayKey: day,
  },
) as GoalNudgeEntity;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  late MockSettingsDb settingsDb;
  late MockGoalFollowService follows;
  late MockEveningPlanPrompts prompts;
  late MockDomainLogger logger;
  late MockAgentRepository repository;
  late Map<String, String?> stored;
  late List<GoalNudgeEntity> nudges;

  setUp(() {
    settingsDb = MockSettingsDb();
    follows = MockGoalFollowService();
    prompts = MockEveningPlanPrompts();
    repository = MockAgentRepository();
    stored = {};
    nudges = [];
    when(() => settingsDb.itemsByKeys(any())).thenAnswer((_) async => stored);
    when(() => settingsDb.saveSettingsItem(any(), any())).thenAnswer((
      invocation,
    ) async {
      stored[invocation.positionalArguments.first as String] =
          invocation.positionalArguments.last as String;
      return 1;
    });
    when(() => follows.followedGoal(any())).thenAnswer((_) async => null);
    when(
      () => follows.follow(
        followerAgentId: any(named: 'followerAgentId'),
        followedAgentId: any(named: 'followedAgentId'),
      ),
    ).thenAnswer((_) async {});
    logger = MockDomainLogger();
    when(() => prompts.setUp()).thenAnswer((_) async {});
    when(() => prompts.raiseStart(any())).thenAnswer((_) async => true);
    when(
      () => repository.getEntitiesByAgentId(
        dailyOsPlannerAgentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => nudges);
  });

  ProviderContainer world() {
    final container = ProviderContainer(
      overrides: [
        settingsDbProvider.overrideWithValue(settingsDb),
        goalFollowServiceProvider.overrideWithValue(follows),
        eveningPlanPromptsProvider.overrideWithValue(prompts),
        domainLoggerProvider.overrideWithValue(logger),
        agentRepositoryProvider.overrideWithValue(repository),
        updateNotificationsProvider.overrideWithValue(
          MockUpdateNotifications(),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('the prompts write the banner in the device language and refresh '
      'the banners', () async {
    final sync = MockAgentSyncService();
    final notifications = MockUpdateNotifications();
    final written = <AgentDomainEntity>[];
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(() => sync.upsertEntity(any())).thenAnswer((invocation) async {
      written.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    final container = ProviderContainer(
      overrides: [
        agentRepositoryProvider.overrideWithValue(repository),
        agentSyncServiceProvider.overrideWithValue(sync),
        journalDbProvider.overrideWithValue(MockJournalDb()),
        persistenceLogicProvider.overrideWithValue(MockPersistenceLogic()),
        goalAgentServiceProvider.overrideWithValue(MockGoalAgentService()),
        goalHabitCompletionServiceProvider.overrideWithValue(
          MockGoalHabitCompletionService(),
        ),
        updateNotificationsProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(container.dispose);

    final raised = await container
        .read(eveningPlanPromptsProvider)
        .raiseStart(DateTime(2024, 3, 15, 21));

    expect(raised, isTrue);
    final nudge = written.whereType<GoalNudgeEntity>().single;
    expect(nudge.id, 'evening_plan_nudge:dayplan-2024-03-16:start');
    expect(nudge.brief.headline, isNotEmpty);
    verify(
      () => notifications.notifyUiOnly({eveningPlanNotification}),
    ).called(1);
  });

  group('settings', () {
    test(
      'start off, with the reminder at 20:30 and no followed goal',
      () async {
        final settings = await world().read(eveningPlanSettingsProvider.future);

        expect(settings.enabled, isFalse);
        expect(settings.reminderMinutes, 20 * 60 + 30);
        expect(settings.followedGoalAgentId, isNull);
      },
    );

    test('read what the device stored and the goal the planning goal '
        'follows', () async {
      stored = {
        dailyOsEveningPlanEnabledSettingsKey: 'true',
        dailyOsEveningPlanReminderMinutesSettingsKey: '1260',
      };
      when(
        () => follows.followedGoal(eveningPlanningGoalAgentId),
      ).thenAnswer((_) async => 'journal-goal');

      final settings = await world().read(eveningPlanSettingsProvider.future);

      expect(settings.enabled, isTrue);
      expect(settings.reminderMinutes, 1260);
      expect(settings.followedGoalAgentId, 'journal-goal');
    });

    test('turning the prompt on sets up the planning goal first; turning it '
        'off leaves the goal alone', () async {
      final container = world();
      final controller = container.read(eveningPlanSettingsProvider.notifier);

      await controller.setEnabled(enabled: true);

      verifyInOrder([
        () => prompts.setUp(),
        () => settingsDb.saveSettingsItem(
          dailyOsEveningPlanEnabledSettingsKey,
          'true',
        ),
      ]);
      expect(
        container.read(eveningPlanSettingsProvider).requireValue.enabled,
        isTrue,
      );

      await controller.setEnabled(enabled: false);

      verifyNever(() => prompts.setUp());
      expect(stored[dailyOsEveningPlanEnabledSettingsKey], 'false');
      expect(
        container.read(eveningPlanSettingsProvider).requireValue.enabled,
        isFalse,
      );
    });

    test('the reminder time and the followed goal change without touching '
        'each other', () async {
      final container = world();
      final controller = container.read(eveningPlanSettingsProvider.notifier);

      await controller.setReminderMinutes(21 * 60);
      await controller.setFollowedGoal('journal-goal');

      final settings = container.read(eveningPlanSettingsProvider).requireValue;
      expect(settings.reminderMinutes, 21 * 60);
      expect(settings.followedGoalAgentId, 'journal-goal');
      expect(stored[dailyOsEveningPlanReminderMinutesSettingsKey], '1260');
      verify(
        () => follows.follow(
          followerAgentId: eveningPlanningGoalAgentId,
          followedAgentId: 'journal-goal',
        ),
      ).called(1);

      await controller.setFollowedGoal(null);
      expect(
        container
            .read(eveningPlanSettingsProvider)
            .requireValue
            .followedGoalAgentId,
        isNull,
      );
    });
  });

  test('a setting stored while another was on its way is not undone by '
      'it', () async {
    final following = Completer<void>();
    when(
      () => follows.follow(
        followerAgentId: any(named: 'followerAgentId'),
        followedAgentId: any(named: 'followedAgentId'),
      ),
    ).thenAnswer((_) => following.future);
    final container = world();
    final controller = container.read(eveningPlanSettingsProvider.notifier);
    await container.read(eveningPlanSettingsProvider.future);

    final follow = controller.setFollowedGoal('journal-goal');
    await controller.setReminderMinutes(21 * 60);
    following.complete();
    await follow;

    final settings = container.read(eveningPlanSettingsProvider).requireValue;
    expect(settings.reminderMinutes, 21 * 60);
    expect(settings.followedGoalAgentId, 'journal-goal');
  });

  group('eveningPlanReminderAt', () {
    test('is this evening for a time before midnight', () {
      expect(
        eveningPlanReminderAt(DateTime(2024, 3, 15, 9), 20 * 60 + 30),
        DateTime(2024, 3, 15, 20, 30),
      );
      expect(
        eveningPlanReminderAt(DateTime(2024, 3, 15, 23), 20 * 60 + 30),
        DateTime(2024, 3, 15, 20, 30),
      );
    });

    test('past midnight still means the evening that began yesterday', () {
      expect(
        eveningPlanReminderAt(DateTime(2024, 3, 16, 1), 20 * 60 + 30),
        DateTime(2024, 3, 15, 20, 30),
      );
    });

    test('a time after midnight belongs to the evening it ends', () {
      expect(
        eveningPlanReminderAt(DateTime(2024, 3, 15, 22), 30),
        DateTime(2024, 3, 16, 0, 30),
      );
      expect(
        eveningPlanReminderAt(DateTime(2024, 3, 16, 0, 10), 30),
        DateTime(2024, 3, 16, 0, 30),
      );
    });
  });

  group('the reminder', () {
    void runAt(DateTime now, void Function(FakeAsync async) body) =>
        fakeAsync((async) => withClock(async.getClock(now), () => body(async)));

    test('raises the banner at its time, once, and again the next evening', () {
      stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
      runAt(DateTime(2024, 3, 15, 20), (async) {
        final container = world()
          ..listen(eveningPlanReminderProvider, (_, _) {});
        async.flushMicrotasks();
        verifyNever(() => prompts.raiseStart(any()));

        async.elapse(const Duration(minutes: 30));
        verify(
          () => prompts.raiseStart(DateTime(2024, 3, 15, 20, 30)),
        ).called(1);

        async.elapse(const Duration(hours: 23, minutes: 59));
        verifyNever(() => prompts.raiseStart(any()));
        async.elapse(const Duration(minutes: 1));
        verify(
          () => prompts.raiseStart(DateTime(2024, 3, 16, 20, 30)),
        ).called(1);
        container.dispose();
      });
    });

    test('a prompt that cannot be raised is logged, and the next evening '
        'raises again', () {
      when(
        () => prompts.raiseStart(any()),
      ).thenAnswer((_) async => throw StateError('banner store down'));
      stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
      runAt(DateTime(2024, 3, 15, 22, 10), (async) {
        final container = world()
          ..listen(eveningPlanReminderProvider, (_, _) {});
        async
          ..flushMicrotasks()
          ..elapse(Duration.zero);

        verify(
          () => logger.error(
            LogDomain.dailyOs,
            any(that: isA<StateError>()),
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'eveningPlan',
            message: 'raising the evening prompt failed',
          ),
        ).called(1);

        // To 20:30 the next evening.
        async.elapse(const Duration(hours: 22, minutes: 20));
        verify(
          () => prompts.raiseStart(DateTime(2024, 3, 16, 20, 30)),
        ).called(1);
        container.dispose();
      });
    });

    test('an app opened after the time offers the session at once', () {
      stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
      runAt(DateTime(2024, 3, 15, 22, 10), (async) {
        final container = world()
          ..listen(eveningPlanReminderProvider, (_, _) {});
        // The settings load, then the provider that waits on them rebuilds.
        async
          ..flushMicrotasks()
          ..elapse(Duration.zero);

        verify(
          () => prompts.raiseStart(DateTime(2024, 3, 15, 22, 10)),
        ).called(1);
        container.dispose();
      });
    });

    test('does nothing while the prompt is off, and stops when disposed', () {
      runAt(DateTime(2024, 3, 15, 20), (async) {
        final container = world()
          ..listen(eveningPlanReminderProvider, (_, _) {});
        async
          ..flushMicrotasks()
          ..elapse(const Duration(days: 2));
        verifyNever(() => prompts.raiseStart(any()));
        container.dispose();
      });

      stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
      runAt(DateTime(2024, 3, 15, 20), (async) {
        final container = world()
          ..listen(eveningPlanReminderProvider, (_, _) {});
        async.flushMicrotasks();
        container.dispose();
        async.elapse(const Duration(days: 2));
        verifyNever(() => prompts.raiseStart(any()));
      });
    });
  });

  group('a followed goal done', () {
    test('raises the banner at once for the planning goal while the prompt '
        'is on', () async {
      stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
      final now = DateTime(2024, 3, 15, 19, 12);

      await withClock(
        Clock.fixed(now),
        () => eveningPlanFollowedGoalDone(
          world().read(_ref),
          eveningPlanningGoalAgentId,
          'journal-goal',
        ),
      );

      verify(() => prompts.raiseStart(now)).called(1);
    });

    test('does nothing for another goal or while the prompt is off', () async {
      await eveningPlanFollowedGoalDone(
        world().read(_ref),
        eveningPlanningGoalAgentId,
        'journal-goal',
      );
      stored = {dailyOsEveningPlanEnabledSettingsKey: 'true'};
      await eveningPlanFollowedGoalDone(
        world().read(_ref),
        'some-other-goal',
        'journal-goal',
      );

      verifyNever(() => prompts.raiseStart(any()));
    });
  });

  group('the banner source', () {
    List<NudgeBannerEntry> entriesOf(ProviderContainer container) =>
        container.read(activeEveningPlanNudgesProvider).requireValue;

    void runAt(DateTime now, void Function(FakeAsync async) body) =>
        fakeAsync((async) => withClock(async.getClock(now), () => body(async)));

    test('offers an active banner as a tap into the chat of its plan day', () {
      nudges = [
        _nudge(EveningPlanPromptKind.start, staleAt: DateTime(2024, 3, 16)),
      ];
      runAt(DateTime(2024, 3, 15, 21), (async) {
        final container = world()
          ..listen(activeEveningPlanNudgesProvider, (_, _) {});
        async.flushMicrotasks();

        final entry = entriesOf(container).single;
        expect(entry.nudge.brief.headline, 'Banner start');
        expect(entry.subjectTitle, 'Evening plan');
        expect(entry.kind, NudgeBannerKind.goal);
        expect(entry.tapRoute, '/calendar/plan/2024-03-16');
        container.dispose();
      });
    });

    test('drops the offer to plan at midnight by itself: one prompt an '
        'evening', () {
      nudges = [
        _nudge(EveningPlanPromptKind.start, staleAt: DateTime(2024, 3, 16)),
      ];
      runAt(DateTime(2024, 3, 15, 23, 30), (async) {
        final container = world()
          ..listen(activeEveningPlanNudgesProvider, (_, _) {});
        async.flushMicrotasks();
        expect(entriesOf(container), hasLength(1));

        async
          ..elapse(const Duration(minutes: 31))
          ..flushMicrotasks();
        expect(entriesOf(container), isEmpty);
        container.dispose();
      });
    });

    test('lists the newest banner first, and leaves "not today" to the '
        'dock', () {
      nudges = [
        _nudge(EveningPlanPromptKind.start, staleAt: DateTime(2024, 3, 16)),
        _nudge(
          EveningPlanPromptKind.start,
          staleAt: DateTime(2024, 3, 17),
          day: '2024-03-17',
        ).copyWith(
          brief: const NudgeBrief(
            headline: 'Banner later',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          activatedAt: DateTime(2024, 3, 15, 20, 30),
          dismissedForDayAt: DateTime(2024, 3, 15, 20, 45),
        ),
      ];
      runAt(DateTime(2024, 3, 15, 21), (async) {
        final container = world()
          ..listen(activeEveningPlanNudgesProvider, (_, _) {});
        async.flushMicrotasks();

        expect(
          entriesOf(container).map((entry) => entry.nudge.brief.headline),
          ['Banner later', 'Banner start'],
        );
        container.dispose();
      });
    });

    test('leaves out banners that were retired or name no plan day', () {
      nudges = [
        _nudge(
          EveningPlanPromptKind.start,
          staleAt: DateTime(2024, 3, 16),
          status: NudgeStatus.retired,
        ),
        _nudge(
          EveningPlanPromptKind.start,
          staleAt: DateTime(2024, 3, 17),
          day: 'not-a-day',
        ),
      ];
      runAt(DateTime(2024, 3, 15, 21), (async) {
        final container = world()
          ..listen(activeEveningPlanNudgesProvider, (_, _) {});
        async.flushMicrotasks();

        expect(entriesOf(container), isEmpty);
        container.dispose();
      });
    });
  });
}
