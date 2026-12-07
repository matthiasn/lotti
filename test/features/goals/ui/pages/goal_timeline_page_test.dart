import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/goals/model/goal_assessment.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_composer.dart';
import 'package:lotti/features/goals/ui/goal_action_bar.dart';
import 'package:lotti/features/goals/ui/goal_assessment_widgets.dart';
import 'package:lotti/features/goals/ui/pages/goal_timeline_page.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../relationships/helpers/check_in_speech_fakes.dart';

void main() {
  late FakeAudioRecorderController recorder;
  setUp(() => recorder = FakeAudioRecorderController());

  final now = DateTime(2026, 8, 18, 9);

  AgentIdentityEntity identity(AgentLifecycle lifecycle) =>
      AgentDomainEntity.agent(
        id: 'agent-1',
        agentId: 'agent-1',
        kind: AgentKinds.goalAgent,
        displayName: 'Fitness',
        lifecycle: lifecycle,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {'cat-1'},
        currentStateId: 'agent-1:state',
        config: const AgentConfig(),
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ) as AgentIdentityEntity;

  setUp(() async {
    beamToNamedOverride = null;
    await setUpTestGetIt();
  });
  tearDown(() async {
    beamToNamedOverride = null;
    await tearDownTestGetIt();
  });

  Future<void> pump(
    WidgetTester tester, {
    AgentLifecycle lifecycle = AgentLifecycle.active,
    void Function(String)? onBeam,
    Future<AgentDomainEntity?> Function()? identityRead,
    List<GoalTimelineItem> items = const [],
  }) {
    beamToNamedOverride = onBeam;
    return withClock(
      Clock.fixed(now),
      () => tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const GoalTimelinePage(agentId: 'agent-1'),
          overrides: [
            agentIdentityProvider('agent-1').overrideWith(
              (ref) => identityRead != null
                  ? identityRead()
                  : Future.syncValue(identity(lifecycle)),
            ),
            goalTimelineItemsProvider('agent-1').overrideWithValue(items),
            goalCheckInsLoadProvider(
              'agent-1',
            ).overrideWithValue(GoalCheckInsLoad.settled),
            goalCategoryIdProvider('agent-1').overrideWith((ref) async => null),
            audioRecorderControllerProvider.overrideWith(() => recorder),
            goalCaptureTargetProvider(
              'agent-1',
            ).overrideWith((ref) async => 'goal-1'),
            goalEntryIdProvider('agent-1').overrideWithValue('goal-1'),
          ],
        ),
      ),
    );
  }

  testWidgets('titles itself Check-ins and renders the rail', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.text('Check-ins'), findsWidgets);
    expect(
      find.textContaining('Tell your agent what is actually going on'),
      findsOneWidget,
    );
  });

  testWidgets('a check-in tapped here opens over this history, so back '
      'returns here rather than to the goal page or the Logbook', (
    tester,
  ) async {
    final routes = <String>[];
    await pump(
      tester,
      onBeam: routes.add,
      items: [
        GoalTextCheckIn(
          JournalEntry(
            meta: Metadata(
              id: 'n1',
              createdAt: now,
              updatedAt: now,
              dateFrom: now,
              dateTo: now,
            ),
            entryText: const EntryText(plainText: 'Gym bag is packed.'),
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gym bag is packed.'));
    await tester.pump();

    expect(routes, ['/goals/details/agent-1/timeline/entries/n1']);
  });

  testWidgets('before the goal has loaded: the spinner under the way back, '
      'never an untitled history inviting a recording', (tester) async {
    final never = Completer<AgentDomainEntity?>();
    await pump(tester, identityRead: () => never.future);
    await tester.pump();

    expect(find.byType(DesignSystemSpinner), findsOneWidget);
    expect(
      find.textContaining('Tell your agent what is actually going on'),
      findsNothing,
    );
  });

  testWidgets('a failed read says so and Try again reads the goal again', (
    tester,
  ) async {
    var reads = 0;
    await pump(
      tester,
      identityRead: () async {
        reads++;
        throw StateError('agent database unavailable');
      },
    );
    await tester.pumpAndSettle();

    expect(find.text("This goal's page didn't load."), findsOneWidget);
    final before = reads;
    await tester.tap(find.byKey(const ValueKey('goal-page-retry')));
    await tester.pumpAndSettle();
    expect(reads, greaterThan(before));
  });

  testWidgets('a link to a goal that is gone says so, and back returns to '
      'its page', (tester) async {
    final beamed = <String>[];
    await pump(tester, identityRead: () async => null, onBeam: beamed.add);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('goal-page-not-found')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('goal-page-state-back')));
    expect(beamed.last, goalDetailPath('agent-1'));
  });

  testWidgets("an active goal docks the goal's own bar: recording and "
      'writing stay one tap away from a long history', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();

    final bar = tester.widget<GoalActionBar>(find.byType(GoalActionBar));
    expect(bar.route, '/goals/details/agent-1/timeline');
    // Nothing else to add from the history: the plus is the goal page's.
    expect(bar.onAdd, isNull);
    expect(find.byKey(GoalActionBar.micKey), findsOneWidget);

    await tester.tap(find.byKey(GoalActionBar.writeKey));
    await tester.pumpAndSettle();
    expect(find.byType(GoalCheckInComposer), findsOneWidget);
  });

  testWidgets('back returns to the goal, not to the goals list', (
    tester,
  ) async {
    final navigated = <String>[];
    await pump(tester, onBeam: navigated.add);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // The timeline is stacked on the goal; popping past it would drop the
    // user two levels.
    expect(navigated, ['/goals/details/agent-1']);
  });

  testWidgets('a dormant goal is readable but offers no capture', (
    tester,
  ) async {
    await pump(tester, lifecycle: AgentLifecycle.dormant);
    await tester.pumpAndSettle();

    expect(find.byType(GoalActionBar), findsNothing);
  });

  testWidgets('the full history reopens a reflection through the shared '
      'sheet', (tester) async {
    // The inline card only previews three beats; older reflections are
    // reachable only here, so this page must reopen them exactly like the
    // preview does.
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'agent-1:spec-v1',
      agentId: 'agent-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Fitness',
      statement: 'Walk twice each rolling week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 2,
      ),
      createdAt: now,
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final record = GoalAssessmentRecord(
      id: 'r1',
      day: DateTime.utc(2026, 8, 17),
      specVersionId: 'agent-1:spec-v1',
      rating: DayVerdict.met,
      createdAt: DateTime(2026, 8, 17, 21),
      provenance: DayVerdictProvenance.ratedByUser,
    );
    await withClock(
      Clock.fixed(now),
      () => tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const GoalTimelinePage(agentId: 'agent-1'),
          overrides: [
            agentIdentityProvider(
              'agent-1',
            ).overrideWith((ref) async => identity(AgentLifecycle.active)),
            goalAgentHealthProvider('agent-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: 1.0,
                reportOneLiner: null,
                pendingProposals: 0,
                spec: spec,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            goalAgentProgressViewProvider('agent-1').overrideWith(
              (ref) async => GoalProgressView(
                today: DateTime.utc(2026, 8, 18),
                habits: [
                  GoalHabitProgressView(
                    habitId: 'walk',
                    name: 'Walk',
                    targetCount: 2,
                    days: [
                      for (var offset = 6; offset >= 0; offset--)
                        GoalProgressDay(
                          day: DateTime.utc(
                            2026,
                            8,
                            18,
                          ).subtract(Duration(days: offset)),
                          value: 0,
                        ),
                    ],
                    successfulWeeks: 0,
                  ),
                ],
              ),
            ),
            goalAssessmentHistoryProvider(
              'agent-1',
            ).overrideWith((ref) async => [record]),
            goalTimelineItemsProvider(
              'agent-1',
            ).overrideWithValue([GoalReflectionItem(record)]),
            goalCheckInEntriesProvider(
              'agent-1',
            ).overrideWithValue(const []),
            goalCaptureTargetProvider(
              'agent-1',
            ).overrideWith((ref) async => 'goal-1'),
            audioRecorderControllerProvider.overrideWith(() => recorder),
            goalEntryIdProvider('agent-1').overrideWithValue('goal-1'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Met'), findsOneWidget);
    await tester.tap(find.textContaining('Daily reflection'));
    await tester.pumpAndSettle();

    // The same sheet the day strip and the inline preview open, arriving on
    // the recorded verdict.
    expect(find.byType(GoalDayAssessmentSheet), findsOneWidget);
  });
}
