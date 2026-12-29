/// Deterministic design-review captures of the goal agent's page, framed on
/// its hero "Agent's read" card: a goal at risk with a stale report, at phone
/// and desktop widths, dark and light, with the companion on and off — a
/// journaling goal whose structured report answers what the user said, that
/// goal's full check-in history, and the page while a check-in records in its
/// bar, the agent's open question riding above it.
///
/// PNGs are written to `LOTTI_SCREENSHOT_DIR`, or
/// `screenshots/goal_agent_detail` when only `LOTTI_CAPTURE_SCREENSHOTS=true`
/// is set. Run with:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/lotti-goal-agent-screenshots \
///   fvm flutter test \
///   test/features/goals/ui/pages/goal_agent_detail_page_screenshots_test.dart
/// ```
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_providers.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_part.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/demo/media/demo_media_asset.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_charter_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/goals/ui/goal_action_bar.dart';
import 'package:lotti/features/goals/ui/goal_earlier_days_sheet.dart';
import 'package:lotti/features/goals/ui/pages/goal_agent_detail_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_timeline_page.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/journal_image_fixtures.dart';
import '../../../../helpers/manual_demo_world.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/change_set_factories.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../../habits/test_utils.dart';
import '../../../relationships/helpers/check_in_speech_fakes.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_habit_fixtures.dart';
import '../../helpers/goal_task_fixtures.dart';

const _subdir = 'goal_agent_detail';

/// What the penguin does when a session is about to be skipped.
final HabitDefinition _promise = habitFlossing.copyWith(
  id: 'promise-mobility',
  name: 'I stretch for five minutes on the ice shelf',
  cue: 'When I want to skip a session',
  goalAgentId: _agentId,
);
final _now = DateTime(2026, 8, 16, 18);
const _agentId = 'goal-1';

const _tldr =
    'Two of three stretching sessions this week, and the weekend is still '
    'open. One more session by Sunday keeps the goal on its feet.';

final _identity = AgentDomainEntity.agent(
  id: _agentId,
  agentId: _agentId,
  kind: AgentKinds.goalAgent,
  displayName: 'Stretch coach',
  lifecycle: AgentLifecycle.active,
  mode: AgentInteractionMode.autonomous,
  allowedCategoryIds: const {},
  currentStateId: '$_agentId:state',
  config: const AgentConfig(),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  vectorClock: null,
) as AgentIdentityEntity;

final _spec = AgentDomainEntity.goalSpecVersion(
  id: '$_agentId:spec-v1',
  agentId: _agentId,
  version: 1,
  status: GoalSpecVersionStatus.active,
  authoredBy: 'user',
  title: 'Stretch three times a week',
  statement: 'Stretch three times a week.',
  criteria: const GoalCriterion.habit(
    criterionId: 'c1',
    habitId: 'habit-stretch',
    window: GoalWindow.rollingDays(count: 7),
    targetCount: 3,
  ),
  createdAt: DateTime(2026),
  vectorClock: null,
) as GoalSpecVersionEntity;

/// The habit the goal counts, and its last seven days: done on two of them.
final HabitDefinition _stretch = habitFlossing.copyWith(
  id: 'habit-stretch',
  name: 'Stretch on the ice shelf',
);

final GoalProgressView _week = GoalProgressView(
  today: DateTime.utc(2026, 8, 16),
  habits: [
    GoalHabitProgressView(
      habitId: 'habit-stretch',
      criterionId: 'c1',
      name: 'Stretch on the ice shelf',
      targetCount: 3,
      days: [
        for (var ago = 6; ago >= 0; ago--)
          GoalProgressDay(
            day: DateTime.utc(2026, 8, 16).subtract(Duration(days: ago)),
            value: ago == 2 || ago == 4 ? 1 : 0,
            targetSatisfied: ago == 2 || ago == 4,
          ),
      ],
      successfulWeeks: 0,
    ),
  ],
);

/// The same week with its two sessions recorded as the journal holds them,
/// which is what the earlier-day sheet reads a day's state from.
final GoalProgressView _weekRecorded = GoalProgressView(
  today: _week.today,
  habits: [
    for (final habit in _week.habits)
      GoalHabitProgressView(
        habitId: habit.habitId,
        criterionId: habit.criterionId,
        name: habit.name,
        targetCount: habit.targetCount,
        days: [
          for (final day in habit.days)
            GoalProgressDay(
              day: day.day,
              value: day.value,
              targetSatisfied: day.targetSatisfied,
              habitCompletionType: day.value > 0
                  ? HabitCompletionType.success
                  : null,
            ),
        ],
        successfulWeeks: habit.successfulWeeks,
      ),
  ],
);

/// A goal measured by the time spent checking in — a journal — and the
/// report a wake writes once it has read what the check-ins said.
final _journalSpec = AgentDomainEntity.goalSpecVersion(
  id: '$_agentId:spec-v1',
  agentId: _agentId,
  version: 1,
  status: GoalSpecVersionStatus.active,
  authoredBy: 'user',
  title: 'Journal about the colony move',
  statement: 'Journal ten minutes a day about the colony move.',
  criteria: const GoalCriterion.checkInTime(
    criterionId: 'c1',
    window: GoalWindow.rollingDays(count: 7),
    aggregation: GoalAggregation.sum,
    targetMinutes: 70,
  ),
  createdAt: DateTime(2026),
  vectorClock: null,
) as GoalSpecVersionEntity;

const _journalTldr =
    'Five check-ins this week, all about the move to the north ridge — the '
    'question has shifted from whether to go to when.';

final _journalSections = <String, Object?>{
  GoalReportSectionKeys.reflection:
      'On Monday you said the new ice shelf feels too exposed for the '
      'chicks; by Thursday you were weighing the north ridge instead and '
      'asked what the colony would lose by waiting. You promised to scout '
      'the ridge on Saturday — that is the thread worth following.',
  GoalReportSectionKeys.currentPeriod: "Today's check-in is in: 12 minutes.",
  GoalReportSectionKeys.rollingWindow:
      '73 minutes over the last 7 days, against a 70-minute target.',
  GoalReportSectionKeys.nextActions: [
    'Scout the north ridge on Saturday, as you planned.',
    "Say what you found there in Saturday's check-in.",
  ],
};

/// The journal's check-ins on the rail beside the dashboard: Thursday's
/// recording with its transcript, Monday's written note.
final _journalCheckIns = <GoalTimelineItem>[
  GoalAudioCheckIn(
    JournalAudio(
      meta: Metadata(
        id: 'checkin-thursday',
        createdAt: DateTime(2026, 8, 13, 19),
        updatedAt: DateTime(2026, 8, 13, 19, 12),
        dateFrom: DateTime(2026, 8, 13, 19),
        dateTo: DateTime(2026, 8, 13, 19, 12),
      ),
      data: AudioData(
        dateFrom: DateTime(2026, 8, 13, 19),
        dateTo: DateTime(2026, 8, 13, 19, 12),
        audioFile: 'checkin-thursday.m4a',
        audioDirectory: '/audio/',
        duration: const Duration(minutes: 12),
      ),
      entryText: const EntryText(
        plainText:
            'I keep coming back to the north ridge. The ice shelf looked '
            'safe in spring, but the wind has changed and the chicks would '
            'be out in the open all winter. The ridge is a longer walk to '
            'the water, though, and the older birds will not like that. '
            'What would we lose by waiting a season? I want to scout it on '
            'Saturday before I make up my mind.',
      ),
    ),
  ),
  GoalTextCheckIn(
    JournalEntry(
      meta: Metadata(
        id: 'checkin-monday',
        createdAt: DateTime(2026, 8, 10, 19),
        updatedAt: DateTime(2026, 8, 10, 19, 9),
        dateFrom: DateTime(2026, 8, 10, 19),
        dateTo: DateTime(2026, 8, 10, 19, 9),
      ),
      entryText: const EntryText(
        plainText:
            'The new ice shelf feels too exposed for the chicks. Talked it '
            'over with the elders; nobody wants to move twice.',
      ),
    ),
  ),
];

/// What the north ridge looked like on Thursday, and the shelf on Wednesday:
/// the demo world's own pictures, as the user would add them.
final _goalPhotos = <GoalTimelineItem>[
  GoalPhotosItem([
    for (final (index, file) in _photoFiles.take(3).indexed)
      _photo('ridge-$index', file, DateTime(2026, 8, 13, 17, 40 - index)),
  ]),
  GoalPhotosItem([_photo('shelf', _photoFiles.last, DateTime(2026, 8, 12, 9))]),
];

const _photoFiles = [
  'manual_task_cover_headset_walk.webp',
  'ice_pad_weather.webp',
  'water_recycler.webp',
  'manual_task_cover_habitat.webp',
];

JournalImage _photo(String id, String file, DateTime at) {
  final image = buildJournalImage(id: id, imageFile: file);
  return image.copyWith(
    meta: image.meta.copyWith(dateFrom: at, dateTo: at),
  );
}

/// The pictures of [_goalPhotos], decodable, by file. Fetched once per
/// process on the real event loop, as the people captures fetch theirs.
final _photoBytes = <String, Uint8List>{};

Future<void> _fetchPhotos() async {
  for (final file in _photoFiles) {
    final asset = demoMediaAssets.firstWhere((a) => a.fileName == file);
    _photoBytes[file] = await downloadManualDemoMedia(asset.uri);
  }
}

/// Writes the photos to disk and decodes each at the strip's size before the
/// page mounts: a file decode begun under the fake clock never completes.
Future<void> _warmPhotos(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(home: SizedBox(key: ValueKey('precache-host'))),
  );
  final context = tester.element(find.byKey(const ValueKey('precache-host')));
  final photos = _goalPhotos.cast<GoalPhotosItem>().expand((row) => row.photos);
  await tester.runAsync(() async {
    for (final photo in photos) {
      final path = createImageFile(
        photo,
        bytes: _photoBytes[photo.data.imageFile],
      );
      await precacheImage(
        cappedFileImage(
          path,
          size: ControlSizes.mediaThumbnail,
          devicePixelRatio: 1,
        ),
        context,
      );
    }
  });
}

/// Saturday's recording about Friday: filed under the day it is about, so
/// it sits under Friday and says when it was recorded (ADR 0201).
final GoalTimelineItem _filedCheckIn = GoalAudioCheckIn(
  JournalAudio(
    meta: Metadata(
      id: 'checkin-saturday',
      createdAt: DateTime(2026, 8, 15, 9),
      updatedAt: DateTime(2026, 8, 15, 9, 4),
      dateFrom: DateTime(2026, 8, 15, 9),
      dateTo: DateTime(2026, 8, 15, 9, 4),
    ),
    data: AudioData(
      dateFrom: DateTime(2026, 8, 15, 9),
      dateTo: DateTime(2026, 8, 15, 9, 4),
      audioFile: 'checkin-saturday.m4a',
      audioDirectory: '/audio/',
      duration: const Duration(minutes: 4),
      referencedDay: DateTime.utc(2026, 8, 14),
    ),
    entryText: const EntryText(
      plainText:
          'Yesterday I walked the whole north ridge with two of the elders. '
          'It is steeper than it looks from the shelf, but there is a '
          'hollow on the lee side where the wind barely reaches.',
    ),
  ),
);

/// What the coach offers after hearing "I stretched on Friday and on
/// Thursday": one check-off per day named, each waiting for the user.
final ChangeSetEntity _habitOffer = makeTestChangeSet(
  agentId: _agentId,
  taskId: _agentId,
  items: const [
    ChangeItem(
      toolName: GoalAgentToolNames.proposeGoalHabitDone,
      args: {
        'habitId': 'habit-stretch',
        'day': '2026-08-15',
        'title': 'Stretch on the ice shelf',
      },
      humanSummary: 'Mark done: Stretch on the ice shelf on 2026-08-15',
    ),
    ChangeItem(
      toolName: GoalAgentToolNames.proposeGoalHabitDone,
      args: {
        'habitId': 'habit-stretch',
        'day': '2026-08-13',
        'title': 'Stretch on the ice shelf',
      },
      humanSummary: 'Mark done: Stretch on the ice shelf on 2026-08-13',
    ),
  ],
);

/// What the coach offers after hearing "I have mapped the krill grounds
/// every day this past week": a new habit, much like one the user has.
final ChangeSetEntity _habitIdea = makeTestChangeSet(
  agentId: _agentId,
  taskId: _agentId,
  items: const [
    ChangeItem(
      toolName: GoalAgentToolNames.proposeGoalHabit,
      args: {
        'title': 'Map the krill grounds',
        'perWeek': 7,
        'days': [
          '2026-08-09',
          '2026-08-10',
          '2026-08-11',
          '2026-08-12',
          '2026-08-13',
          '2026-08-14',
          '2026-08-15',
        ],
        'daysSaid': 'every day this past week',
        'searchWords': ['krill'],
      },
      humanSummary: 'Habit: Map the krill grounds',
    ),
  ],
);

/// A goal just set up: three habits, one with the two weeks the user said
/// they had already done, and a spoken reason, before any report.
final GoalSpecVersionEntity _freshSpec = _spec.copyWith(
  createdAt: DateTime(2026, 8, 16, 17),
  title: 'Share the field guide with the colony',
  statement: 'Share the field guide with the colony.',
  criteria: GoalCriterion.allOf(
    criterionId: 'root',
    criteria: [
      for (final (id, count) in [('sketch', 7), ('publish', 1), ('tracks', 3)])
        GoalCriterion.habit(
          criterionId: id,
          habitId: id,
          window: const GoalWindow.rollingDays(count: 7),
          targetCount: count,
        ),
    ],
  ),
);

GoalProgressView _freshProgress(int span) => GoalProgressView(
  today: DateTime.utc(2026, 8, 16),
  compositeRule: GoalCompositeRuleKind.all,
  compactWindowDays: span,
  compositeCompactWindow: [for (var i = 0; i < span; i++) DayMarkState.none],
  habits: [
    for (final (id, name, count) in [
      ('sketch', 'Sketch a page', 7),
      ('publish', 'Hang a page on the ice wall', 1),
      ('tracks', 'Look for new tracks', 3),
    ])
      GoalHabitProgressView(
        habitId: id,
        criterionId: id,
        name: name,
        targetCount: count,
        days: [
          for (var ago = span - 1; ago >= 0; ago--)
            GoalProgressDay(
              day: DateTime.utc(2026, 8, 16).subtract(Duration(days: ago)),
              value: id == 'sketch' && ago > 0 && ago < 15 ? 1 : 0,
              targetSatisfied: id == 'sketch' && ago > 0 && ago < 9,
              habitCompletionType: id == 'sketch' && ago > 0 && ago < 15
                  ? HabitCompletionType.success
                  : null,
            ),
        ],
        successfulWeeks: 0,
      ),
  ],
);

final _freshCharter = JournalAudio(
  meta: Metadata(
    id: 'charter-1',
    createdAt: DateTime(2026, 8, 16, 17),
    updatedAt: DateTime(2026, 8, 16, 17),
    dateFrom: DateTime(2026, 8, 16, 17),
    dateTo: DateTime(2026, 8, 16, 17, 1),
  ),
  data: AudioData(
    dateFrom: DateTime(2026, 8, 16, 17),
    dateTo: DateTime(2026, 8, 16, 17, 1),
    audioFile: 'charter-1.m4a',
    audioDirectory: '/audio/',
    duration: const Duration(seconds: 58),
  ),
  entryText: const EntryText(
    plainText:
        'So, um, the field guide is, you know, pretty much what I do in the '
        'evenings anyway, I have sketched a page every day for the past two '
        'weeks, and, um, well, I would like the others to actually see it. '
        'So a page a day, and one of them goes up on the ice wall every '
        'week, and, um, I want to go out and look for new tracks, let us say '
        'three times a week, and yeah, that is it really, I think.',
  ),
);

/// The goal's page is the one on screen, so its bar holds the take.
MockNavService _goalPageNav() {
  final nav = MockNavService();
  final active = ValueNotifier<String>('/goals/details/$_agentId');
  when(() => nav.activeRoute).thenAnswer((_) => active.value);
  when(() => nav.activeRouteChanges).thenReturn(active);
  return nav;
}

Future<void> _capture(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Brightness brightness,
  required bool companion,
  bool journal = false,
  bool menuOpen = false,
  bool addMenu = false,
  bool loadFailed = false,
  bool history = false,
  bool takeRunning = false,
  bool cards = false,
  bool habitOffer = false,
  bool earlierDays = false,
  bool filedDay = false,
  bool dayPicker = false,
  bool fresh = false,
  bool habitIdea = false,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  applyScreenshotDevice(tester, device);
  final report = journal
      ? makeTestReport(
          agentId: _agentId,
          createdAt: _now.subtract(const Duration(hours: 3)),
          tldr: _journalTldr,
          content: _journalTldr,
          provenance: {
            GoalReportProvenanceKeys.sections: _journalSections,
            // The Monday and Thursday check-ins its reflection answers.
            GoalReportProvenanceKeys.checkInsAnswered: const [
              '2026-08-10T19:00:00.000Z',
              '2026-08-13T19:00:00.000Z',
            ],
          },
        )
      : makeTestReport(
          agentId: _agentId,
          createdAt: _now.subtract(const Duration(hours: 3)),
          tldr: _tldr,
          content:
              '$_tldr\n\n## Next step\n\nA short session on Saturday morning.',
          // The read's blocks, as a wake stores them (ADR 0201).
          provenance: habitOffer
              ? {
                  GoalReportProvenanceKeys.surface: goalReportSurface(
                    surfaceId: goalReportSurfaceId,
                    blocks: const [
                      (
                        component: GoalBlockComponents.callout,
                        goalId: _agentId,
                        text:
                            'Two sessions in. One more by Sunday and the '
                            'week is yours.',
                        tone: GoalCalloutTones.celebrate,
                      ),
                      (
                        component: GoalBlockComponents.progress,
                        goalId: _agentId,
                        text: null,
                        tone: null,
                      ),
                    ],
                  ).message,
                }
              : const {},
        );
  final state = makeTestState(
    agentId: _agentId,
    updatedAt: _now,
  ).copyWith(reportStaleAt: _now.subtract(const Duration(minutes: 30)));

  // The goal is filed in a category, which its header's selector names.
  final wellbeing = CategoryDefinition(
    id: 'cat-wellbeing',
    name: 'Wellbeing',
    color: '#4CAF93',
    createdAt: _now,
    updatedAt: _now,
    vectorClock: null,
    private: false,
    active: true,
  );
  final cache = MockEntitiesCacheService();
  when(() => cache.getCategoryById(any())).thenReturn(null);
  when(() => cache.getCategoryById(wellbeing.id)).thenReturn(wellbeing);
  final documents = Directory.systemTemp.createTempSync('goal_page_');
  await setUpTestGetIt(
    additionalSetup: () => getIt
      ..registerSingleton<EntitiesCacheService>(cache)
      ..registerSingleton<Directory>(documents),
  );
  addTearDown(() async {
    await tearDownTestGetIt();
    documents.deleteSync(recursive: true);
  });
  if (journal && !filedDay) await _warmPhotos(tester);

  await withClock(Clock.fixed(_now), () async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: screenshotBoundaryKey,
        child: makeTestableWidgetNoScroll(
          // The goal's own page, or its full check-in history.
          history
              ? const GoalTimelinePage(agentId: _agentId)
              : const GoalAgentDetailPage(agentId: _agentId),
          theme: brightness == Brightness.dark
              ? DesignSystemTheme.dark()
              : DesignSystemTheme.light(),
          mediaQueryData: MediaQueryData(size: device.size),
          overrides: [
            if (fresh) ...[
              goalAgentProgressViewForSpanProvider.overrideWith(
                (ref, request) async =>
                    _freshProgress(request.historyDays ?? 7),
              ),
            ],
            goalCharterEntriesProvider(
              _agentId,
            ).overrideWith((ref) async => [if (fresh) _freshCharter]),
            entitiesCacheServiceProvider.overrideWithValue(cache),
            goalCategoryIdProvider(
              _agentId,
            ).overrideWith((ref) async => wellbeing.id),
            configFlagProvider.overrideWith(
              (ref, flagName) => Stream.value(switch (flagName) {
                enableCompanionFlag => companion,
                enableAiSummaryTtsFlag => true,
                _ => false,
              }),
            ),
            ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
            spokenTrackLoaderProvider.overrideWithValue(
              (clip, text) async => throw StateError('no voice in captures'),
            ),
            // Her everyday outfit, not the session's random one.
            ...companionLookOverrides(),
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 16)).copyWith(
                  habitDefinitions: [_stretch],
                ),
              ),
            ),
            habitsNowProvider.overrideWithValue(() => DateTime(2026, 8, 16, 9)),
            // The goal's week as its today block counts it: two of three,
            // today still open.
            if (!journal && !fresh)
              goalAgentProgressViewForSpanProvider(
                (agentId: _agentId, historyDays: 7),
              ).overrideWith(
                (ref) async => earlierDays ? _weekRecorded : _week,
              ),
            agentIdentityProvider(_agentId).overrideWith(
              (ref) async => loadFailed
                  ? throw StateError('agent database unavailable')
                  : journal
                  ? _identity.copyWith(displayName: 'Journal coach')
                  : _identity,
            ),
            goalAgentHealthProvider(_agentId).overrideWith(
              (ref) async => (
                trackStatus: fresh
                    ? null
                    : journal
                    ? GoalTrackStatus.onTrack
                    : GoalTrackStatus.atRisk,
                attainment: journal ? 1.0 : 0.66,
                reportOneLiner: fresh
                    ? null
                    : journal
                    ? 'The north ridge is now the question.'
                    : 'Two of three sessions so far.',
                pendingProposals: habitOffer || habitIdea ? 1 : 0,
                spec: fresh
                    ? _freshSpec
                    : journal
                    ? _journalSpec
                    : _spec,
                direction: null,
                deficit: 1,
                buffer: null,
              ),
            ),
            selfTargetedSuggestionListProvider(_agentId).overrideWith(
              (ref) async => makeTestSuggestionList([
                if (habitOffer) _habitOffer,
                if (habitIdea) _habitIdea,
              ]),
            ),
            goalHabitMatchesProvider.overrideWith(
              (ref, asked) async => [
                GoalHabitMatch(
                  habit: goalTestHabit('krill', 'Count krill'),
                  sameName: false,
                  doneLately: 6,
                ),
              ],
            ),
            agentMessagesByThreadProvider(
              _agentId,
            ).overrideWith((ref) async => {}),
            agentReportProvider(_agentId).overrideWith(
              (ref) async => fresh ? null : report,
            ),
            // Nothing learned yet — without this the panel has no store to
            // read and the capture shows its load error.
            agentKnowledgeProvider(_agentId).overrideWith(
              (ref) async =>
                  const AgentKnowledgeView(confirmed: [], proposed: []),
            ),
            agentStateProvider(_agentId).overrideWith(
              (ref) async =>
                  fresh ? state.copyWith(reportStaleAt: null) : state,
            ),
            goalTimelineItemsProvider(
              _agentId,
            ).overrideWith(
              (ref) => journal
                  ? [
                      if (filedDay) _filedCheckIn,
                      _journalCheckIns.first,
                      if (!filedDay) ..._goalPhotos,
                      ..._journalCheckIns.skip(1),
                    ]
                  : const [],
            ),
            goalCheckInsLoadProvider(
              _agentId,
            ).overrideWithValue(GoalCheckInsLoad.settled),
            // The agent asked something after the last check-in: it rides
            // the bar until the user answers.
            goalOpenQuestionProvider(_agentId).overrideWithValue(
              journal || habitOffer || fresh
                  ? null
                  : AgentChatMessage(
                      id: 'question-1',
                      role: AgentChatRole.agent,
                      text: 'What got in the way of Thursday’s session?',
                      createdAt: DateTime(2026, 8, 16, 7),
                    ),
            ),
            goalEntryIdProvider(_agentId).overrideWithValue('goal-row-1'),
            // The goal's promise, kept twice this week.
            goalPromiseProvider(
              _agentId,
            ).overrideWith((ref) => Stream.value(fresh ? null : _promise)),
            goalPromiseKeptProvider(
              _promise.id,
            ).overrideWith((ref) async => (thisWeek: 2, today: false)),
            // The tasks serving the goal: one due, one more open, one done.
            goalTasksProvider(_agentId).overrideWith(
              (ref) async => fresh
                  ? const []
                  : [
                      goalTestTask(
                        'task-class',
                        title: 'Book the Saturday mobility class',
                        due: DateTime(2026, 8, 22),
                      ),
                      goalTestTask(
                        'task-routine',
                        title: 'Pick a morning routine',
                      ),
                      goalTestTask(
                        'task-mat',
                        title: 'Buy a yoga mat',
                        doneAt: DateTime(2026, 8, 12),
                      ),
                    ],
            ),
            // At rest, or a check-in recording in the bar's own row.
            audioRecorderControllerProvider.overrideWith(
              () => FakeAudioRecorderController(
                runningFor: takeRunning ? 'goal-row-1' : null,
              ),
            ),
            navServiceProvider.overrideWithValue(_goalPageNav()),
          ],
        ),
      ),
    );
    // She never settles: pump frames by hand.
    await settleFrames(tester, 20);
    if (takeRunning) {
      // The recorder exists once something has opened it, as the mic did.
      ProviderScope.containerOf(
        tester.element(find.byType(GoalAgentDetailPage)),
      ).read(audioRecorderControllerProvider);
      await settleFrames(tester, 20);
    }
  });
  if (cards) {
    // Past the read: the next step, the promise and what the goal is for.
    await tester.drag(
      find.byKey(const ValueKey('goal-agent-read-card')),
      const Offset(0, -620),
      warnIfMissed: false,
    );
    await settleFrames(tester, 20);
  }
  if (habitOffer) {
    // One row per day named, in the coach's own card, each for the user to
    // confirm or dismiss.
    final rows = find.descendant(
      of: find.byKey(const ValueKey('goal-agent-read-card')),
      matching: find.byType(ProposalRow, skipOffstage: false),
    );
    expect(rows, findsNWidgets(2));
    for (final day in ['Saturday, August 15', 'Thursday, August 13']) {
      expect(
        find.text(
          'Habit · Mark done: Stretch on the ice shelf, $day',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    }
    expect(find.text('Confirm all', skipOffstage: false), findsOneWidget);
  }
  if (habitIdea) {
    // The row says how often, which days, where they come from, and that the
    // user may already have it.
    expect(find.byType(ProposalRow, skipOffstage: false), findsOneWidget);
    expect(
      find.textContaining('every day this past week', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.textContaining('Count krill', skipOffstage: false),
      findsOneWidget,
    );
  }
  if (habitOffer && device == proDevice) {
    // A phone shows the read first: scroll to the offer under it.
    await captureScreenshot(
      tester,
      'habit_offer_read_${device.name}_'
      '${brightness == Brightness.dark ? 'dark' : 'light'}',
      subdir: _subdir,
    );
    await tester.drag(
      find.byKey(const ValueKey('goal-agent-read-card')),
      const Offset(0, -560),
      warnIfMissed: false,
    );
    await settleFrames(tester, 20);
  }
  if (earlierDays) {
    // The last three days, from the card at the top of the page.
    await tester.tap(find.byKey(const ValueKey('goal-today-earlier-day')));
    await settleFrames(tester, 30);
    // The three days before today, newest first, for the goal's habit.
    expect(find.byType(GoalEarlierDaysSheet), findsOneWidget);
    // Each day says what is recorded for it: Friday is done and offers
    // nothing more; Saturday and Thursday are open and can be marked.
    Finder inDay(String day, Finder matching) => find.descendant(
      of: find.byKey(ValueKey('goal-earlier-day-habit-stretch-$day')),
      matching: matching,
    );
    for (final (day, heading) in [
      ('2026-08-15', 'Saturday, August 15'),
      ('2026-08-13', 'Thursday, August 13'),
    ]) {
      expect(find.text(heading), findsOneWidget);
      expect(inDay(day, find.text('Mark done')), findsOneWidget);
      expect(inDay(day, find.byIcon(LottiIcons.confirmCircled)), findsNothing);
    }
    expect(find.text('Friday, August 14'), findsOneWidget);
    expect(
      inDay('2026-08-14', find.byIcon(LottiIcons.confirmCircled)),
      findsOneWidget,
    );
    expect(inDay('2026-08-14', find.text('Mark done')), findsNothing);
  }
  if (filedDay) {
    // Recorded on the 15th, filed under the day it is about: the 14th, with
    // when it was made on its row.
    expect(find.text('Friday, August 14'), findsOneWidget);
    expect(find.textContaining('Recorded Aug 15'), findsOneWidget);
    expect(find.text('Change day'), findsNWidgets(2));
  }
  if (dayPicker) {
    // The day a recording is about, from its row.
    await tester.tap(
      find.byKey(const ValueKey('goal-checkin-day-checkin-saturday')),
    );
    await settleFrames(tester, 30);
    // The day it was made and the three before it, the filed one chosen.
    expect(find.text('Which day is this about?'), findsOneWidget);
    for (final day in [
      'Saturday, August 15',
      'Friday, August 14',
      'Thursday, August 13',
      'Wednesday, August 12',
    ]) {
      expect(find.text(day), findsWidgets);
    }
    expect(find.text('The day it was recorded'), findsOneWidget);
  }
  if (menuOpen) {
    // The overflow menu every agent surface shares with the person page.
    await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
    await settleFrames(tester, 20);
  }
  if (addMenu) {
    await tester.tap(find.byKey(GoalActionBar.addKey));
    await settleFrames(tester, 20);
  }

  final theme = brightness == Brightness.dark ? 'dark' : 'light';
  await captureScreenshot(
    tester,
    addMenu
        ? 'add_menu_${device.name}_$theme'
        : habitIdea
        ? 'habit_idea_${device.name}_$theme'
        : fresh
        ? 'new_goal_${device.name}_$theme'
        : loadFailed
        ? 'load_failed_${device.name}_$theme'
        : dayPicker
        ? 'check_in_day_picker_${device.name}_$theme'
        : filedDay
        ? 'check_in_filed_day_${device.name}_$theme'
        : habitOffer
        ? 'habit_offer_${device.name}_$theme'
        : earlierDays
        ? 'earlier_days_${device.name}_$theme'
        : history
        ? 'check_in_history_${device.name}_$theme'
        : takeRunning
        ? 'take_running_${device.name}_$theme'
        : cards
        ? 'cards_${device.name}_$theme'
        : journal
        ? 'journal_report_${device.name}_$theme'
        : menuOpen
        ? 'menu_${device.name}_$theme'
        : '${device.name}_${companion ? 'companion' : 'badge'}_$theme',
    subdir: _subdir,
  );
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'goal-agent-detail screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  setUpAll(() async {
    await loadScreenshotFonts();
    await _fetchPhotos();
  });

  for (final device in [desktopDevice, proDevice]) {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      for (final companion in [false, true]) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        final face = companion ? 'companion' : 'badge';
        testWidgets('${device.name} $face $theme', (tester) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            companion: companion,
          );
        });
      }
      final theme = brightness == Brightness.dark ? 'dark' : 'light';
      testWidgets('${device.name} menu $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          menuOpen: true,
        );
      });
      testWidgets('${device.name} add menu $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          addMenu: true,
        );
      });
      testWidgets('${device.name} new goal $theme', (tester) async {
        await _capture(
          tester,
          // The whole page at once, to its last section.
          device: ScreenshotDevice(
            device.name,
            Size(device.size.width, device == proDevice ? 2300 : 1700),
            device.devicePixelRatio,
          ),
          brightness: brightness,
          companion: false,
          fresh: true,
        );
      });
      testWidgets('${device.name} habit idea $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          fresh: true,
          habitIdea: true,
        );
      });
      testWidgets('${device.name} load failed $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          loadFailed: true,
        );
      });
      testWidgets('${device.name} check-in history $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          journal: true,
          history: true,
        );
      });
      testWidgets('${device.name} take running $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          takeRunning: true,
        );
      });
      testWidgets('${device.name} cards under the read $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          journal: true,
          cards: true,
        );
      });
      testWidgets('${device.name} habit offer $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          habitOffer: true,
        );
      });
      testWidgets('${device.name} earlier days $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          earlierDays: true,
        );
      });
      testWidgets('${device.name} check-in filed day $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          journal: true,
          history: true,
          filedDay: true,
        );
      });
      testWidgets('${device.name} check-in day picker $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          journal: true,
          history: true,
          filedDay: true,
          dayPicker: true,
        );
      });
      testWidgets('${device.name} journal report $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          companion: false,
          journal: true,
        );
      });
    }
  }
}
