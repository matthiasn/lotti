/// Screenshot harness for the Daily OS Day page — the agenda and the day
/// timeline (planned vs recorded lanes) plus the planner-knowledge
/// surfacing.
///
/// Renders a realistic "plan vs reality" day: a full day of planned blocks
/// and a full day of recorded sessions that diverge the way real days do
/// (late starts, an unplanned incident, a skipped block, one session still
/// running). The page is mounted through the real `DailyOsNextRoot` inside
/// the shell's sidebar or launcher, so every capture carries the root's
/// masthead and week strip; the manual's planner-chat captures open the
/// day's planning chat beside the day (over it on a phone) with a stored
/// conversation. PNGs land in `screenshots/daily_os_next/` (gitignored) for
/// design review. Not a golden test — assertions only guard that each
/// scenario renders.
///
/// Opt-in (real-font loading leaks process-wide — see the harness). Run:
/// `LOTTI_SCREENSHOT_DIR=/tmp/day_page fvm flutter test \
///   test/features/daily_os_next/ui/pages/day_page_screenshots_test.dart`
library;

import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_briefing_data.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/task_progress_state.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_providers.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/services/day_activity_repository.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_preferences_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_activity_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/ui/daily_os_dock_action.dart';
import 'package:lotti/features/daily_os_next/ui/pages/daily_os_next_root.dart';
import 'package:lotti/features/daily_os_next/ui/pages/day_page.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/agenda_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_summary.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_companion.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_strip.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_events_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_goals_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_plan_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_briefing.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_chat_pane.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_opener.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_task_totals_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_week_strip.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/sidebar_calendar.dart';
import 'package:lotti/features/design_system/components/navigation/desktop_navigation_sidebar.dart';
import 'package:lotti/features/design_system/components/time_pickers/design_system_picker_wheels.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/features/tasks/state/task_preview_provider.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/misc/contact_support_row.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:lotti/widgets/settings/settings_picker_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/manual_demo_world.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../habits/test_utils.dart';
import '../../../tts/test_utils.dart';
import '../../day_log_fixtures.dart';
import '../../screenshot_harness.dart';
import '../../test_doubles/mock_day_agent.dart';

/// Mid-afternoon so the now-line sits inside the day and one recorded
/// session can be in progress.
final DateTime _now = DateTime(2026, 6, 8, 15, 55);
final DateTime _day = DateTime(2026, 6, 8);
late ManualDemoWorld _manualWorld;
Directory? _manualDocumentsDirectory;
String _t(String en, String de) => manualScreenshotText(en: en, de: de);

// The plan's categories are the demo world's own — the same ids, names and
// colours a task resolves to live — so every surface paints one task in one
// hue. `_health` is the one category the demo world lacks; the fixture
// defines it for the mocks below, in a hue no other category is near.
final _deepWork = DayAgentCategory(
  id: manualDemoCategoryId,
  name: _t('Penguin Operations', 'Pinguinbetrieb'),
  colorHex: '4AB6E8',
);
final _client = DayAgentCategory(
  id: demoHabitatCategoryId,
  name: _t('Habitat Engineering', 'Habitat-Technik'),
  colorHex: '7BD3A0',
);
final _health = DayAgentCategory(
  id: 'cat-human',
  name: _t('Human Maintenance', 'Menschenwartung'),
  colorHex: 'E879F9',
);
final _admin = DayAgentCategory(
  id: demoLogisticsCategoryId,
  name: _t('Logistics & Supply', 'Logistik & Nachschub'),
  colorHex: 'F2A65A',
);

/// The categories of the day's plan, as the entities cache holds them.
EntitiesCacheService _categoryCache() {
  final cache = MockEntitiesCacheService();
  final categories = [
    for (final category in [_deepWork, _client, _health, _admin])
      _manualWorld.category.copyWith(
        id: category.id,
        name: category.name,
        color: '#${category.colorHex}',
      ),
  ];
  when(() => cache.sortedCategories).thenReturn(categories);
  when(() => cache.getCategoryById(any())).thenAnswer(
    (invocation) => categories
        .where((c) => c.id == invocation.positionalArguments.first)
        .firstOrNull,
  );
  return cache;
}

/// Each of the day's tasks in the category its plan block names, so the
/// live category the page resolves agrees with the plan.
Map<String, String> get _taskCategories => {
  manualRollCallTaskId: _admin.id,
  manualOrbitalHabitatTaskId: _deepWork.id,
  manualLaunchReviewTaskId: _client.id,
  manualLunchTaskId: _health.id,
  manualSardineFuturesTaskId: _client.id,
  manualFishFeederTaskId: _deepWork.id,
  manualPenguinPassengerTaskId: _admin.id,
  manualHeadsetWalkTaskId: _health.id,
};

DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 6, 8, hour, minute);

TimeBlock _planned(
  String id,
  String title,
  DateTime start,
  DateTime end,
  DayAgentCategory category, {
  String? reason,
  int? sessionIndex,
  int? sessionTotal,
  String? taskId,
}) => TimeBlock(
  id: id,
  title: title,
  start: start,
  end: end,
  type: TimeBlockType.ai,
  state: TimeBlockState.drafted,
  category: category,
  reason: reason,
  sessionIndex: sessionIndex,
  sessionTotal: sessionTotal,
  taskId: taskId,
);

TimeBlock _tracked(
  String id,
  String title,
  DateTime start,
  DateTime end,
  DayAgentCategory category, {
  TimeBlockState state = TimeBlockState.completed,
  String? taskId,
}) => TimeBlock(
  id: 'actual:$id',
  taskId: taskId,
  title: title,
  start: start,
  end: end,
  type: TimeBlockType.manual,
  state: state,
  category: category,
);

/// A full planned day for the Director of Interplanetary Penguin Logistics.
DraftPlan _plan() {
  final blocks = [
    _planned(
      'blk-review',
      _t('Emperor penguin roll call', 'Kaiserpinguine durchzählen'),
      _at(8, 30),
      _at(9),
      _admin,
      taskId: manualRollCallTaskId,
    ),
    _planned(
      'blk-deep',
      _t(
        'Inspect orbital penguin habitat',
        'Pinguin-Habitat im Orbit inspizieren',
      ),
      _at(9),
      _at(11),
      _deepWork,
      reason: _t(
        'Best done before Mission Control and the penguins get chatty',
        'Am besten, bevor Missionskontrolle und Pinguine gesprächig werden',
      ),
      taskId: manualOrbitalHabitatTaskId,
    ),
    TimeBlock(
      id: 'blk-buffer',
      title: _t('Buffer', 'Puffer'),
      start: _at(11),
      end: _at(11, 15),
      type: TimeBlockType.buffer,
      state: TimeBlockState.drafted,
      category: _admin,
    ),
    _planned(
      'blk-design',
      _t('Project Waddle launch review', 'Startprüfung für Project Waddle'),
      _at(11, 15),
      _at(12),
      _client,
      taskId: manualLaunchReviewTaskId,
    ),
    _planned(
      'blk-lunch',
      _t(
        'Lunch (coffee is not a vegetable)',
        'Mittagspause (Kaffee ist kein Gemüse)',
      ),
      _at(12),
      _at(13),
      _health,
      taskId: manualLunchTaskId,
    ),
    _planned(
      'blk-followup',
      _t('Negotiate sardine futures', 'Sardinen-Futures verhandeln'),
      _at(13),
      _at(14, 30),
      _client,
      taskId: manualSardineFuturesTaskId,
    ),
    _planned(
      'blk-slides',
      _t('Zero-gravity fish feeder', 'Schwerelos-Futterautomat'),
      _at(14, 30),
      _at(16),
      _deepWork,
      sessionIndex: 1,
      sessionTotal: 2,
      reason: _t(
        'The fish are least suspicious immediately after lunch',
        'Direkt nach dem Mittagessen sind die Fische am wenigsten misstrauisch',
      ),
      taskId: manualFishFeederTaskId,
    ),
    _planned(
      'blk-email',
      _t(
        'Legal: Is a penguin a passenger?',
        'Rechtsfrage: Ist ein Pinguin ein Passagier?',
      ),
      _at(16, 15),
      _at(17),
      _admin,
      taskId: manualPenguinPassengerTaskId,
    ),
    _planned(
      'blk-run',
      _t('Walk without a headset', 'Spaziergang ohne Headset'),
      _at(17, 30),
      _at(18),
      _health,
      taskId: manualHeadsetWalkTaskId,
    ),
  ];

  return DraftPlan(
    dayDate: _day,
    blocks: blocks,
    bands: [
      EnergyBand(
        start: _at(9),
        end: _at(12),
        level: EnergyLevel.high,
        label: _t('HIGH ENERGY', 'HOHE ENERGIE'),
      ),
      EnergyBand(
        start: _at(13),
        end: _at(15),
        level: EnergyLevel.low,
        label: _t('POST-LUNCH DIP', 'MITTAGSTIEF'),
      ),
      EnergyBand(
        start: _at(16),
        end: _at(18),
        level: EnergyLevel.secondWind,
        label: _t('SECOND WIND', 'ZWEITER SCHWUNG'),
      ),
    ],
    // Blocks sum to 525m (8h45m) — capacity leaves an honest 15m gap.
    capacityMinutes: 540,
    scheduledMinutes: 525,
    agendaItems: [
      AgendaItem(
        id: 'ag-review',
        taskId: manualRollCallTaskId,
        title: _t(
          'Emperor penguin roll call',
          'Kaiserpinguine durchzählen',
        ),
        category: _admin,
        linkedBlockIds: const ['blk-review'],
        totalEstimateMinutes: 30,
        progress: 1,
        state: AgendaItemState.done,
      ),
      AgendaItem(
        id: 'ag-deep',
        taskId: manualOrbitalHabitatTaskId,
        title: _t(
          'Inspect orbital penguin habitat',
          'Pinguin-Habitat im Orbit inspizieren',
        ),
        category: _deepWork,
        linkedBlockIds: const ['blk-deep'],
        totalEstimateMinutes: 120,
        progress: 1,
        state: AgendaItemState.done,
      ),
      AgendaItem(
        id: 'ag-design',
        taskId: manualLaunchReviewTaskId,
        title: _t(
          'Project Waddle launch review',
          'Startprüfung für Project Waddle',
        ),
        category: _client,
        linkedBlockIds: const ['blk-design'],
        totalEstimateMinutes: 45,
        progress: 1,
        state: AgendaItemState.done,
      ),
      AgendaItem(
        id: 'ag-lunch',
        taskId: manualLunchTaskId,
        title: _t(
          'Lunch (coffee is not a vegetable)',
          'Mittagspause (Kaffee ist kein Gemüse)',
        ),
        category: _health,
        linkedBlockIds: const ['blk-lunch'],
        totalEstimateMinutes: 60,
        progress: 1,
        state: AgendaItemState.done,
      ),
      // The 13:05–14:55 recording on the timeline closed this out — the
      // agenda must agree with the lane (no cross-view contradictions).
      AgendaItem(
        id: 'ag-followup',
        taskId: manualSardineFuturesTaskId,
        title: _t('Negotiate sardine futures', 'Sardinen-Futures verhandeln'),
        category: _client,
        linkedBlockIds: const ['blk-followup'],
        totalEstimateMinutes: 90,
        progress: 1,
        state: AgendaItemState.done,
      ),
      AgendaItem(
        id: 'ag-slides',
        taskId: manualFishFeederTaskId,
        title: _t('Zero-gravity fish feeder', 'Schwerelos-Futterautomat'),
        category: _deepWork,
        linkedBlockIds: const ['blk-slides'],
        totalEstimateMinutes: 180,
        progress: 0.4,
        state: AgendaItemState.inProgress,
      ),
      AgendaItem(
        id: 'ag-email',
        taskId: manualPenguinPassengerTaskId,
        title: _t(
          'Legal: Is a penguin a passenger?',
          'Rechtsfrage: Ist ein Pinguin ein Passagier?',
        ),
        category: _admin,
        linkedBlockIds: const ['blk-email'],
        totalEstimateMinutes: 45,
      ),
      AgendaItem(
        id: 'ag-run',
        taskId: manualHeadsetWalkTaskId,
        title: _t('Walk without a headset', 'Spaziergang ohne Headset'),
        category: _health,
        linkedBlockIds: const ['blk-run'],
        totalEstimateMinutes: 30,
      ),
    ],
  );
}

List<DayActivityEntry> _activityEntries() {
  DayProcessingJob job({
    required String id,
    required DateTime createdAt,
    required DayProcessingJobStatus status,
    DayProcessingFailureClass? failureClass,
    String? transcript,
  }) => DayProcessingJob(
    id: 'job-$id',
    status: status,
    dayId: 'dayplan-2026-06-08',
    payload: TranscribeAudioPayload(
      activityEntryId: id,
      recordingSessionId: 'session-$id',
      audioId: 'audio-$id',
      audioPath: '/tmp/$id.wav',
    ),
    createdAt: createdAt,
    updatedAt: createdAt,
    requestedAt: createdAt,
    nextAttemptAt: createdAt,
    attempts: status == DayProcessingJobStatus.succeeded ? 1 : 3,
    generation: 2,
    lastFailureClass: failureClass,
    resultTranscript: transcript,
    completedAt: status == DayProcessingJobStatus.succeeded ? createdAt : null,
  );

  final readyAt = _at(8, 20);
  final waitingAt = _at(15, 35);
  return [
    DayActivityEntry(
      id: 'activity-gym-check-in',
      kind: DayActivityEntryKind.recording,
      createdAt: readyAt,
      processingJob: job(
        id: 'activity-gym-check-in',
        createdAt: readyAt,
        status: DayProcessingJobStatus.succeeded,
        transcript: _t(
          'Protect the habitat inspection this morning and leave a buffer '
              'before Mission Control.',
          'Schütze heute Vormittag die Habitat-Inspektion und lasse einen '
              'Puffer vor der Missionskontrolle.',
        ),
      ),
    ),
    DayActivityEntry(
      id: 'activity-afternoon-check-in',
      kind: DayActivityEntryKind.recording,
      createdAt: waitingAt,
      processingJob: job(
        id: 'activity-afternoon-check-in',
        createdAt: waitingAt,
        status: DayProcessingJobStatus.waitingForNetwork,
        failureClass: DayProcessingFailureClass.network,
      ),
    ),
  ];
}

/// Recorded reality: late starts, an escaped penguin nobody planned,
/// lunch without the walk, the afternoon running long, slides still in
/// progress under the now-line, email triage never happened (yet).
List<TimeBlock> _actuals() => [
  _tracked(
    'review',
    _t('Emperor penguin roll call', 'Kaiserpinguine durchzählen'),
    _at(8, 42),
    _at(9, 5),
    _admin,
    taskId: manualRollCallTaskId,
  ),
  _tracked(
    'deep',
    _t(
      'Inspect orbital penguin habitat',
      'Pinguin-Habitat im Orbit inspizieren',
    ),
    _at(9, 5),
    _at(10, 38),
    _deepWork,
    taskId: manualOrbitalHabitatTaskId,
  ),
  _tracked(
    'incident',
    _t(
      'Retrieve penguin from ventilation duct',
      'Pinguin aus dem Lüftungsschacht holen',
    ),
    _at(10, 40),
    _at(11, 2),
    _client,
  ),
  _tracked(
    'design',
    _t('Project Waddle launch review', 'Startprüfung für Project Waddle'),
    _at(11, 18),
    _at(12, 5),
    _client,
    taskId: manualLaunchReviewTaskId,
  ),
  _tracked(
    'lunch',
    _t('Lunch, technically', 'Technisch gesehen Mittagspause'),
    _at(12, 10),
    _at(12, 50),
    _health,
    taskId: manualLunchTaskId,
  ),
  _tracked(
    'followup',
    _t('Negotiate sardine futures', 'Sardinen-Futures verhandeln'),
    _at(13, 5),
    _at(14, 55),
    _client,
    taskId: manualSardineFuturesTaskId,
  ),
  _tracked(
    'slides',
    _t('Zero-gravity fish feeder', 'Schwerelos-Futterautomat'),
    _at(15, 10),
    _at(15, 45),
    _deepWork,
    state: TimeBlockState.inProgress,
    taskId: manualFishFeederTaskId,
  ),
];

/// The recorded day with the concurrency real days have: a briefing tracked
/// from the same minute as the habitat inspection, a call with a crew member
/// during the sardine negotiation, and a Mission Control status call that
/// runs while the fish-feeder session is still going and gets a check-in of
/// its own — three recordings sharing one stretch of the lane.
List<TimeBlock> _overlappingActuals() => [
  ..._actuals(),
  _tracked(
    'briefing',
    _t('Brief Mission Control', 'Missionskontrolle briefen'),
    _at(9, 5),
    _at(9, 35),
    _client,
  ),
  _tracked(
    'call-pip',
    _t('Call with Pip', 'Telefonat mit Pip'),
    _at(13, 40),
    _at(14, 5),
    _health,
  ),
  _tracked(
    'status-call',
    _t('Mission Control status call', 'Statusanruf Missionskontrolle'),
    _at(15, 5),
    _at(15, 50),
    _client,
  ),
  _tracked(
    'check-in-pip',
    _t('Pip checks in', 'Pip meldet sich'),
    _at(15, 30),
    _at(15, 40),
    _health,
  ),
];

PlannerKnowledgeEntity _knowledge(
  String id,
  String key,
  String hook,
  String statement, {
  required KnowledgeStatus status,
  KnowledgeSource source = KnowledgeSource.agentInferred,
  List<String> tags = const [],
}) => AgentDomainEntity.plannerKnowledge(
  id: id,
  agentId: 'planner-001',
  key: key,
  hook: hook,
  statementText: statement,
  source: source,
  status: status,
  createdAt: _now,
  updatedAt: _now,
  vectorClock: null,
  tags: tags,
) as PlannerKnowledgeEntity;

AgentKnowledgeView _knowledgeView() => AgentKnowledgeView(
  proposed: [
    _knowledge(
      'kn-1',
      'habitat-before-mission-control',
      _t(
        'Habitat work lands before Mission Control wakes',
        'Habitatarbeit vor dem Aufwachen der Missionskontrolle',
      ),
      _t(
        'Habitat inspections started before the first call run 30% longer '
            'before a penguin or executive finds the red button.',
        'Habitatinspektionen vor dem ersten Anruf dauern 30 % länger, bevor '
            'ein Pinguin oder eine Führungskraft den roten Knopf findet.',
      ),
      status: KnowledgeStatus.proposed,
      tags: const ['penguins', 'mornings'],
    ),
    _knowledge(
      'kn-2',
      'walks-skipped-after-escapes',
      _t(
        'Walks get skipped after penguin escapes',
        'Spaziergänge entfallen nach Pinguinausbrüchen',
      ),
      _t(
        'When a penguin enters the ventilation system, the planned walk is '
            'usually dropped — protect it explicitly.',
        'Gerät ein Pinguin in die Lüftung, entfällt der geplante Spaziergang '
            'meistens – schütze ihn ausdrücklich.',
      ),
      status: KnowledgeStatus.proposed,
      tags: const ['health'],
    ),
  ],
  confirmed: [
    _knowledge(
      'kn-3',
      'no-briefings-before-ten',
      _t('No briefings before 10:00', 'Keine Briefings vor 10:00 Uhr'),
      _t(
        'Keep mornings briefing-free until 10:00 — stated preference.',
        'Vormittage bis 10:00 Uhr briefingfrei halten – geäußerte Präferenz.',
      ),
      status: KnowledgeStatus.confirmed,
      source: KnowledgeSource.userStated,
      tags: const ['mornings'],
    ),
  ],
);

class _ScreenshotPreferencesController extends DailyOsPreferencesController {
  new();

  @override
  DailyOsPreferences build() => const DailyOsPreferences();
}

/// The day's agent behind every capture: Reconcile's reading of a check-in,
/// Refine's proposed change and the Shutdown's numbers.
///
/// The pages and controllers are real; only the durable backend responses are
/// deterministic so every capture tells the same connected Project Waddle
/// story.
class _ManualDailyOsAgent extends MockDayAgent {
  new({
    this.live = false,
    this.drafting = false,
    this.leaving = false,
  }) : super(
         pendingLatency: Duration.zero,
         triageLatency: Duration.zero,
         draftLatency: Duration.zero,
         summarizeLatency: Duration.zero,
       );

  /// Only a live plan (its day begun) has proposals; one still ahead is
  /// redrafted instead.
  final bool live;

  /// The morning, with the day the planner drafted waiting to be saved.
  final bool drafting;

  /// Whether that day holds the time the user leaves.
  final bool leaving;

  /// The day the planner drafted in the chat: waiting in the morning, a
  /// receipt with Undo once the day runs on it.
  PlanDiff _draft() {
    final drafted = [
      for (final block in _plan().blocks)
        if (const {
          'blk-deep',
          'blk-followup',
          'blk-slides',
          'blk-run',
        }.contains(block.id))
          block,
      if (leaving) _leaving(),
    ];
    return PlanDiff(
      id: _planDraftId,
      isDraft: true,
      canUndo: !drafting,
      leftOpenCount: drafting ? 0 : 2,
      currentPlan: DraftPlan.emptyForDay(_day),
      changes: [
        for (final (index, block) in drafted.indexed)
          PlanDiffChange(
            id: 'draft-${block.id}',
            itemIndex: index,
            kind: PlanDiffChangeKind.added,
            title: block.title,
            taskId: block.taskId,
            category: block.category,
            reason: '',
            toStart: block.start,
            toEnd: block.end,
            // The user named the hour of the sardine negotiation.
            timeSuggested:
                block.id != 'blk-followup' && block.id != 'blk-leaving',
            buffer: block.type == TimeBlockType.buffer,
            decision: drafting
                ? PlanDiffChangeDecision.pending
                : PlanDiffChangeDecision.accepted,
          ),
      ],
    );
  }

  @override
  Future<PlanDiff?> diffForId(DateTime date, String changeSetId) async =>
      changeSetId == _planDraftId
      ? _draft()
      : super.diffForId(date, changeSetId);

  /// The task the planner proposed in the chat, waiting for Create or Skip.
  @override
  Future<DayTaskProposal?> taskProposalForId(DateTime date, String id) async =>
      id == _legalProposalId
      ? DayTaskProposal(
          id: id,
          title: _t(
            'Ask Legal whether a penguin is a passenger',
            'Rechtsabteilung fragen, ob ein Pinguin ein Passagier ist',
          ),
          category: _admin,
          decision: PlanDiffChangeDecision.pending,
          reason: _t(
            'No task holds this yet.',
            'Dafür gibt es noch keine Aufgabe.',
          ),
        )
      : null;

  /// The change the planner proposed in the chat, waiting for a verdict.
  @override
  Future<List<PlanDiff>> pendingDiffsForDate(DateTime date) async {
    if (drafting) return [_draft()];
    if (!live) return const [];
    final currentPlan = _plan();
    return [
      PlanDiff(
        id: 'diff-project-waddle-launch-buffer',
        changes: [
          PlanDiffChange(
            id: 'change-protect-launch-review',
            kind: PlanDiffChangeKind.moved,
            blockId: 'blk-followup',
            title: _t(
              'Negotiate sardine futures',
              'Sardinen-Futures verhandeln',
            ),
            category: _client,
            reason: _t(
              'Protect the launch review and give Mission Control a buffer.',
              'Die Startprüfung schützen und der Missionskontrolle einen Puffer '
                  'geben.',
            ),
            fromStart: _at(13),
            fromEnd: _at(14, 30),
            toStart: _at(13, 30),
            toEnd: _at(15),
          ),
          PlanDiffChange(
            id: 'change-protect-feeder-demo',
            kind: PlanDiffChangeKind.moved,
            blockId: 'blk-slides',
            title: _t('Zero-gravity fish feeder', 'Schwerelos-Futterautomat'),
            category: _deepWork,
            reason: _t(
              'Keep the zero-gravity demo clear of the sardine negotiation.',
              'Die Schwerelos-Demo von der Sardinenverhandlung freihalten.',
            ),
            fromStart: _at(14, 30),
            fromEnd: _at(16),
            toStart: _at(15),
            toEnd: _at(16, 30),
          ),
        ],
        currentPlan: currentPlan,
      ),
    ];
  }
}

/// When the user leaves at six: a buffer until the day ends.
TimeBlock _leaving() => TimeBlock(
  id: 'blk-leaving',
  title: _t('Leaving', 'Feierabend'),
  start: _at(18),
  end: DateTime(_day.year, _day.month, _day.day + 1),
  type: TimeBlockType.buffer,
  state: TimeBlockState.drafted,
  category: _admin,
);

/// The day after the Legal question's time went by without it, and with a
/// set time to leave: a buffer until the day ends.
DraftPlan _missedPlan() {
  final plan = _plan();
  return plan.copyWith(
    blocks: [
      for (final block in plan.blocks)
        if (block.id == 'blk-email')
          block.copyWith(start: _at(15), end: _at(15, 45))
        else
          block,
      _leaving(),
    ],
  );
}

/// The day with the walk along the ice shelf on the plan as well: a block of
/// its own, or time held for the event [eventId].
DraftPlan _walkPlan({String? eventId}) {
  final plan = _plan();
  final block = TimeBlock(
    id: 'blk-walk',
    title: _t('Walk along the ice shelf', 'Spaziergang am Schelfeis'),
    start: _at(18),
    end: _at(19),
    type: TimeBlockType.manual,
    state: TimeBlockState.drafted,
    category: _health,
    eventId: eventId,
  );
  return plan.copyWith(
    blocks: [...plan.blocks, block],
    agendaItems: [
      ...plan.agendaItems,
      AgendaItem(
        id: 'ag-walk',
        title: block.title,
        category: block.category,
        linkedBlockIds: [block.id],
        eventId: eventId,
      ),
    ],
  );
}

/// The day without the Legal question: an hour free, after the fish feeder.
DraftPlan _roomyPlan() {
  final plan = _plan();
  return plan.copyWith(
    blocks: [
      for (final block in plan.blocks)
        if (block.id != 'blk-email') block,
    ],
  );
}

/// The planner's answer once it drafted the day.
String get _draftReply => _t(
  'Here is your day: the fish feeder from 14:30, after the sardine '
      'negotiation, and the walk at 17:30, before six. Save it if it fits, '
      'or tell me what should move.',
  'So könnte dein Tag aussehen: der Futterautomat ab 14:30 Uhr nach der '
      'Sardinenverhandlung, der Spaziergang um 17:30 Uhr vor sechs. '
      'Speichere ihn, wenn er passt, oder sag mir, was sich verschieben '
      'soll.',
);

/// The day the planner drafted in the chat.
const _planDraftId = 'plan_draft:project-waddle';

/// The task the planner proposed for the Legal question, waiting for Create.
const _legalProposalId = 'day_task:penguin-passenger';

/// A conversation that settled the day: its last reply asks nothing.
List<AgentChatMessage> get _savedChat => [
  AgentChatMessage(
    id: 'chat-walk-request',
    role: AgentChatRole.user,
    text: _t(
      'Leave the penguin question to Legal, and keep the walk before six.',
      'Überlass die Pinguin-Frage der Rechtsabteilung, und der Spaziergang '
          'bleibt vor sechs.',
    ),
    createdAt: _at(12, 40),
  ),
  AgentChatMessage(
    id: 'chat-walk-reply',
    role: AgentChatRole.agent,
    text: _t(
      'Done: Legal is off the plan, and the walk stays at 17:30.',
      'Erledigt: Die Rechtsfrage ist raus, der Spaziergang bleibt um 17:30 '
          'Uhr.',
    ),
    createdAt: _at(12, 41),
    operationId: 'chat-walk-request',
  ),
];

/// The morning's planning chat: what the user asked for, and the planner's
/// answer once it drafted the day — with the Legal question proposed as a
/// task for the user to create, and the answers it offers to tap.
List<AgentChatMessage> get _draftChat => [
  AgentChatMessage(
    id: 'chat-plan-request',
    role: AgentChatRole.user,
    text: _t(
      'Plan today: sardine futures at one, finish the zero-gravity fish '
          'feeder, ask Legal whether a penguin is a passenger, and keep '
          'thirty minutes for a walk without a headset before six.',
      'Plane heute: Sardinen-Futures um eins, den Schwerelos-Futterautomaten '
          'fertig bauen, die Rechtsabteilung fragen, ob ein Pinguin ein '
          'Passagier ist, und vor sechs dreißig Minuten für einen Spaziergang '
          'ohne Headset freihalten.',
    ),
    createdAt: _at(8, 5),
  ),
  AgentChatMessage(
    id: 'chat-plan-reply',
    role: AgentChatRole.agent,
    text: _draftReply,
    createdAt: _at(8, 6),
    operationId: 'chat-plan-request',
    surface: AgentReplySurface.compose(
      surfaceId: 'chat-plan-reply',
      text: _draftReply,
      proposalIds: const [_planDraftId, _legalProposalId],
      quickReplies: [
        _t('Move the walk', 'Verschieb den Spaziergang'),
        _t('Start later', 'Später anfangen'),
      ],
    ),
  ),
];

/// A change asked of the live day, and the planner's proposal.
List<AgentChatMessage> get _changeChat => [
  ..._draftChat,
  AgentChatMessage(
    id: 'chat-change-request',
    role: AgentChatRole.user,
    text: _refineRequest,
    createdAt: _at(12, 40),
  ),
  AgentChatMessage(
    id: 'chat-change-reply',
    role: AgentChatRole.agent,
    text: _changeReply,
    createdAt: _at(12, 41),
    operationId: 'chat-change-request',
    surface: AgentReplySurface.compose(
      surfaceId: 'chat-change-reply',
      text: _changeReply,
      proposalIds: const ['diff-project-waddle-launch-buffer'],
    ),
  ),
];

String get _changeReply => _t(
  'Two moves: the sardine negotiation 30 minutes later, and the fish-feeder '
      'demo after the new buffer. Take off what you want to leave as it is.',
  'Zwei Änderungen: die Sardinenverhandlung 30 Minuten später und die '
      'Futterautomaten-Demo nach dem neuen Puffer. Nimm raus, was so bleiben '
      'soll, wie es ist.',
);

/// The day's planning chat, open from the first frame.
/// The planner's profile model, which the briefing card names.
final _plannerSetup = ResolvedAgentSetup(
  status: AgentSetupResolutionStatus.resolved,
  profile: ResolvedProfile(
    thinkingModelId: 'deepseek-v4.1-flash-1017',
    thinkingProvider: testInferenceProvider(
      name: 'Melious',
      inferenceProviderType: InferenceProviderType.melious,
    ),
    thinkingModel: testAiModel(
      name: 'DeepSeek V4.1 Flash',
      providerModelId: 'deepseek-v4.1-flash-1017',
    ),
  ),
);

/// The day briefing the planner wrote at [writtenAt], as the day stores it.
DayBriefingEntity _writtenBriefing(DateTime writtenAt) =>
    AgentDomainEntity.dayBriefing(
      id: dayBriefingEntityId(dayAgentIdForDate(_day)),
      agentId: dailyOsPlannerAgentId,
      dayId: dayAgentIdForDate(_day),
      data: DayBriefingData(
        lead: _t(
          'Record the feeder demo now: it is the last thing holding up the '
              'launch, and Legal still fits at 4:15 PM. The reply to the '
              'harbour has no time yet. There is room for a stretch right '
              'after the demo.',
          'Nimm jetzt die Demo vom Futterautomaten auf: Nur sie hält den '
              'Start noch auf, und die Rechtsabteilung passt dann um 16:15 '
              'Uhr. Für die Antwort an den Hafen fehlt noch die Zeit. Gleich '
              'nach der Demo ist Platz zum Dehnen.',
        ),
        mayNamePrivate: false,
      ),
      createdAt: writtenAt,
      updatedAt: writtenAt,
      vectorClock: null,
    ) as DayBriefingEntity;

/// The tasks due on the day, as the due lists have them.
/// What stands under each task's name, on its own page too.
final Map<String, String> _oneLiners = {
  manualSardineCargoTaskId: _t(
    'Pods are packed; only the reply to the harbour is missing.',
    'Die Kapseln sind gepackt, nur die Antwort an den Hafen fehlt.',
  ),
  manualFishFeederTaskId: _t(
    'Prototype works in zero gravity; the live demo is still to be recorded.',
    'Der Prototyp läuft in der Schwerelosigkeit, die Live-Demo fehlt noch.',
  ),
  manualPenguinPassengerTaskId: _t(
    'Legal has the ticket rules; one question is still open.',
    'Die Rechtsabteilung hat die Ticketregeln, eine Frage ist noch offen.',
  ),
};

class _OpenPlannerChat extends DayPlannerChatOpen {
  @override
  bool? build() => true;
}

/// What the manual asks the planner to change on the live day.
String get _refineRequest => _t(
  'Protect the launch review, move sardine negotiations later, and keep the '
      'fish-feeder demo clear.',
  'Schütze die Startprüfung, verschiebe die Sardinenverhandlung nach hinten '
      'und halte die Futterautomaten-Demo frei.',
);

/// The day page states the redesign is reviewed on.
enum _RedesignSurface { agenda, agendaNoPlan, agendaGoals, day, activity }

Widget _app({
  required Widget home,
  required Brightness brightness,
  required List<Override> overrides,
  required Size size,
  double textScale = 1.0,
}) {
  return RepaintBoundary(
    key: screenshotBoundaryKey,
    child: ProviderScope(
      overrides: withServiceOverrides(overrides),
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(
          builder: LegacyMaterialBridge.builder,
          debugShowCheckedModeBanner: false,
          theme: brightness == Brightness.dark
              ? DesignSystemTheme.dark()
              : DesignSystemTheme.light(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: manualScreenshotLocale,
          home: home,
        ),
      ),
    ),
  );
}

/// The Daily OS tab as the app shell hosts it: the real [DailyOsNextRoot]
/// (which hands the [DayPage] its masthead and seven-day week strip, and on
/// an empty day the composer's check-in) inside the shell's desktop sidebar
/// or the phone's navigation launcher.
Widget _dayShell(ScreenshotDevice device) {
  const root = DailyOsNextRoot();
  if (!device.isPhone) {
    // The shell's sidebar with the always-on destinations, labelled and
    // drawn as `beamer_app_layout_part.dart` builds them: the active Daily
    // OS row expands its month calendar and Time Analysis entry, and the
    // contact row (Manual among it) closes the rail.
    return Builder(
      builder: (context) {
        final messages = context.messages;
        DesktopSidebarDestination destination(
          String label,
          IconData icon, {
          Widget Function()? expandedChildBuilder,
        }) => DesktopSidebarDestination(
          label: label,
          iconBuilder: ({required active}) => Icon(icon),
          expandedChildBuilder: expandedChildBuilder,
        );

        // The shell's own scaffold, which the sidebar's rows draw on.
        return Scaffold(
          backgroundColor: context.designTokens.colors.background.level01,
          body: Row(
            children: [
              DesktopNavigationSidebar(
                destinations: [
                  destination(messages.navTabTitleTasks, LottiIcons.list),
                  destination(
                    messages.navTabTitleCalendar,
                    LottiIcons.today,
                    expandedChildBuilder: () => const DailyOsSidebarSection(),
                  ),
                  destination(messages.navTabTitleJournal, LottiIcons.book),
                ],
                activeIndex: 1,
                onDestinationSelected: (_) {},
                settingsDestination: destination(
                  messages.navTabTitleSettings,
                  LottiIcons.settings,
                ),
                onSettingsSelected: () {},
                onToggleCollapsed: () {},
                footerBand: const ContactSupportRow(),
              ),
              const Expanded(child: root),
            ],
          ),
        );
      },
    );
  }

  return Stack(
    children: [
      root,
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        // The shell docks the day's next step on the launcher's row.
        child: Consumer(
          builder: (context, ref, _) => MobileNavigationLauncher(
            onOpenMenu: () {},
            pageAction: dailyOsDockAction(context, ref),
          ),
        ),
      ),
    ],
  );
}

/// The goal that still asks for something on the captured day.
final _stretchGoal = AgentDomainEntity.agent(
  id: 'goal-stretch',
  agentId: 'goal-stretch',
  kind: AgentKinds.goalAgent,
  displayName: 'Stretch three times a week',
  lifecycle: AgentLifecycle.active,
  mode: AgentInteractionMode.autonomous,
  allowedCategoryIds: const {},
  currentStateId: 'goal-stretch:state',
  config: const AgentConfig(),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  vectorClock: null,
) as AgentIdentityEntity;

/// One stretch of three done this week, today's still open, and the goal's
/// next step is one of the day's due tasks.
final _stretchToday = GoalHomeRow(
  nextStep: switch (_manualWorld.entityById(manualSardineCargoTaskId)) {
    final Task task => task.copyWith(data: task.data.copyWith(due: _day)),
    _ => null,
  },
  nextStepDue: true,
  group: GoalHomeGroup.today,
  count: (done: 1, target: 3, window: const GoalWindow.calendarWeek()),
  openHabits: [
    GoalHabitProgressView(
      habitId: 'habit-stretch',
      name: 'Stretch on the ice shelf',
      targetCount: 3,
      days: [GoalProgressDay(day: GoalWindow.dayUtc(_now), value: 0)],
      successfulWeeks: null,
    ),
  ],
);

/// The same goal behind: nothing planned for it, no next step.
final _stretchBehind = GoalHomeRow(
  group: GoalHomeGroup.today,
  count: _stretchToday.count,
  openHabits: _stretchToday.openHabits,
  catchUp: true,
);

Future<void> _pumpDayPage(
  WidgetTester tester, {
  required ScreenshotDevice device,
  Brightness brightness = Brightness.dark,
  double textScale = 1.0,
  bool showPlannerReview = true,
  List<DayActivityEntry> activityEntries = const [],
  List<DayLogEntry> log = const [],
  List<TimeBlock>? actualBlocks,
  bool companion = false,
  DateTime? briefingWrittenAt,
  bool hasPlan = true,
  List<AgentChatMessage>? chat,
  DraftPlan? plan,
  bool proposesChanges = true,

  /// The morning before the day had a plan: the planner's draft waits.
  bool drafting = false,

  /// Whether that draft holds the time the user leaves.
  bool leaving = false,

  /// Whether the stretch goal is behind.
  bool goalBehind = false,

  /// The time it is, [_now] unless given.
  DateTime? now,
}) async {
  final stretch = goalBehind ? _stretchBehind : _stretchToday;
  applyScreenshotDevice(tester, device);
  final actuals = actualBlocks ?? (drafting ? const <TimeBlock>[] : _actuals());
  final documentsDirectory = _manualDocumentsDirectory;
  if (documentsDirectory == null) {
    throw StateError('Manual screenshot documents directory is unavailable.');
  }
  // The category of a task the planner made, named and drawn as the
  // entities cache holds it.
  final categories = _categoryCache();
  if (chat != null) getIt.registerSingleton<EntitiesCacheService>(categories);
  await withClock(Clock.fixed(now ?? (drafting ? _at(8, 10) : _now)), () async {
    final draft = !hasPlan ? DraftPlan.emptyForDay(_day) : plan ?? _plan();
    await primeManualDemoCoverArt(
      tester,
      documentsDirectory: documentsDirectory,
      world: _manualWorld,
      extents: const [48, 96, 144, 216],
    );
    await tester.pumpWidget(
      _app(
        brightness: brightness,
        size: device.size,
        textScale: textScale,
        overrides: [
          // The root shows the day's plan, or the empty day without one.
          currentDraftPlanProvider.overrideWith(
            (ref, date) async => hasPlan ? draft : null,
          ),
          // The sidebar calendar's plan-day dots.
          dailyOsPlanDaysProvider.overrideWith(
            (ref, month) async => hasPlan ? {_day} : const <DateTime>{},
          ),
          firstDayOfWeekIndexProvider.overrideWith(
            (ref) async => DateTime.monday % 7,
          ),
          // The day's agent, answering Refine and Reconcile with the
          // manual's Project Waddle story.
          dayAgentProvider.overrideWithValue(
            _ManualDailyOsAgent(
              live: hasPlan && !showPlannerReview && proposesChanges,
              drafting: drafting,
              leaving: leaving,
            ),
          ),
          agentIsRunningProvider.overrideWith(
            (ref, agentId) => Stream.value(false),
          ),
          capturesForDateProvider.overrideWith((ref, date) async => const []),
          // Two due tasks the draft found no slot for.
          if (drafting)
            dayOpenDueTasksProvider.overrideWith(
              (ref, date) async => [
                for (final id in [
                  manualRollCallTaskId,
                  manualLaunchReviewTaskId,
                ])
                  if (_manualWorld.entityById(id) case final Task task) task,
              ],
            ),
          // The day's focus: the penguin passenger task.
          dayFocusProvider.overrideWith(
            (ref, date) async => switch (_manualWorld.entityById(
              manualPenguinPassengerTaskId,
            )) {
              final Task task => (
                item: EveningPlanItem(
                  id: task.meta.id,
                  title: task.data.title,
                  taskId: task.meta.id,
                ),
                task: task,
              ),
              _ => null,
            },
          ),
          // What the goals ask for today, as the briefing leads with it: a
          // stretch is still open, the journal entry is written.
          habitsNowProvider.overrideWithValue(() => _now),
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(HabitsState.initial()),
          ),
          activeGoalAgentsProvider.overrideWith((ref) async => [_stretchGoal]),
          goalAgentHealthProvider(_stretchGoal.agentId).overrideWith(
            (ref) async => (
              trackStatus: goalBehind
                  ? GoalTrackStatus.offTrack
                  : GoalTrackStatus.onTrack,
              attainment: null,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          goalHomeRowProvider(_stretchGoal.agentId).overrideWithValue((
            row: stretch,
            behind: goalBehind,
            resolved: true,
          )),
          goalHomeEntriesProvider.overrideWithValue((
            entries: [
              (
                agentId: _stretchGoal.agentId,
                title: _stretchGoal.displayName,
                row: stretch,
                behind: goalBehind,
              ),
              (
                agentId: 'goal-journal',
                title: 'Journal about the colony move',
                row: GoalHomeRow.none,
                behind: false,
              ),
            ],
            resolved: true,
          )),
          // Two goals, one met on the day.
          dayGoalsProvider.overrideWith(
            (ref, date) async => (
              open: [
                (
                  agentId: 'goal-stretch',
                  title: 'Stretch three times a week',
                  measured: DayMarkState.none,
                  verdict: null,
                  progress: (
                    done: 1,
                    target: 3,
                    window: const GoalWindow.calendarWeek(),
                    owed: 2,
                    owedWindow: const GoalWindow.calendarWeek(),
                    metric: null,
                  ),
                ),
                (
                  agentId: 'goal-walk',
                  title: 'Walk 8,000 steps a day',
                  measured: DayMarkState.none,
                  verdict: null,
                  progress: (
                    done: 3100,
                    target: 8000,
                    window: const GoalWindow.day(),
                    owed: 4900,
                    owedWindow: const GoalWindow.day(),
                    metric: const GoalMetricProgressView(
                      name: 'Steps',
                      target: 8000,
                      days: [],
                      unitName: 'steps',
                    ),
                  ),
                ),
              ],
              achieved: const [
                (
                  agentId: 'goal-journal',
                  title: 'Journal about the colony move',
                  measured: DayMarkState.partial,
                  verdict: null,
                  progress: null,
                ),
              ],
            ),
          ),
          // All the time ever spent on the day's tasks, against what each
          // was estimated at: one within, one past it, the rest without one.
          taskProgressControllerProvider.overrideWith2(_TaskProgress.new),
          if (!companion && chat == null)
            configFlagProvider(
              enableEventsFlag,
            ).overrideWith((ref) => Stream.value(true)),
          dayActivityProvider.overrideWith(
            (ref, date) async => activityEntries,
          ),
          dayLogProvider.overrideWith((ref, date) => log),
          dailyOsActualTimeBlocksProvider.overrideWith(
            (ref, date) async => actuals,
          ),
          if (chat != null) ...[
            dayPlannerChatOpenProvider.overrideWith(_OpenPlannerChat.new),
            // A task the planner made, read as the journal holds it, in its
            // category.
            taskPreviewProvider.overrideWith((ref, id) async {
              final task = await getIt<JournalDb>().journalEntityById(id);
              return task is Task ? TaskPreview(task: task) : null;
            }),
            entitiesCacheServiceProvider.overrideWithValue(categories),
          ],
          // A wide day shows its chat by default: an empty conversation
          // unless the capture stores one.
          agentChatProjectionProvider(
            perDayAgentIdForDate(_day),
          ).overrideWith((ref) async => chat ?? const []),
          agentKnowledgeProvider(dailyOsPlannerAgentId).overrideWith(
            (ref) async {
              final view = _knowledgeView();
              return showPlannerReview
                  ? view
                  : AgentKnowledgeView(
                      proposed: const [],
                      confirmed: view.confirmed,
                    );
            },
          ),
          dailyOsPreferencesControllerProvider.overrideWith(
            _ScreenshotPreferencesController.new,
          ),
          // Daily OS is set up, as it is for anyone with a plan to look at:
          // the composer is live rather than waiting on its setup check.
          dailyOsSetupStatusProvider.overrideWith(
            (ref) async => const DailyOsSetupStatus(
              hasInferenceRoute: true,
              hasPreferredName: true,
            ),
          ),
          for (final coverImage in _manualWorld.coverImages)
            createEntryControllerOverride(coverImage),
          agentResolvedSetupProvider(
            dailyOsPlannerAgentId,
          ).overrideWith((ref) async => _plannerSetup),
          if (briefingWrittenAt != null)
            dayBriefingProvider.overrideWith(
              (ref, day) async => _writtenBriefing(briefingWrittenAt),
            ),
          taskOneLinerProvider.overrideWith((ref, id) => _oneLiners[id]),
          // The companion in the header, with her flag and read-aloud on
          // and a device voice; idle, so the capture shows her at rest. The
          // planning chat's captures have read-aloud on for its replies.
          if (companion || chat != null) ...[
            configFlagProvider.overrideWith(
              (ref, flagName) => Stream.value(
                (companion && flagName == enableCompanionFlag) ||
                    flagName == enableAiSummaryTtsFlag,
              ),
            ),
            ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
          ],
        ],
        // DayPage lives inside the app shell in production. Reuse the real
        // design-system mobile bar / desktop sidebar so the captures reflect
        // each breakpoint instead of showing a hollow reserved band.
        home: _dayShell(device),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DailyOsNextRoot)),
    );
    await Future.wait(
      _manualWorld.coverImages.map(
        (image) =>
            container.read(entryControllerProvider(image.meta.id).future),
      ),
    );
    await settleFrames(tester);
  });
  // The root's day navigation: the masthead's seven-day week strip — out of
  // sight only where an open chat covers the day on a phone.
  if (chat == null || device.size.width >= 1000) {
    expect(find.byType(DayWeekStrip), findsOneWidget);
  } else {
    expect(find.byType(DayPlannerChatPage), findsOneWidget);
  }
}

/// The end-of-day shutdown, a page of its own: "Wrap up" beams to its route.
AppLocalizations _messages(WidgetTester tester) =>
    tester.element(find.byType(DayPage)).messages;

/// Taps a PlanViewToggle segment in either rendering mode: by visible label
/// when the toggle is wide enough for text (`.last` skips the invisible
/// width-reserving ghost label), or by glyph once the three-segment toggle
/// collapses to icons at narrow widths / large text scales.
Future<void> _tapPlanViewSegment(
  WidgetTester tester, {
  required String label,
  required IconData icon,
}) async {
  await withClock(Clock.fixed(_now), () async {
    final text = find.text(label);
    if (tester.any(text)) {
      await tester.tap(text.last);
    } else {
      await tester.tap(find.byIcon(icon).last);
    }
    await settleFrames(tester);
  });
}

/// The surface opens on the Day timeline; the agenda captures have to ask
/// for the Agenda projection explicitly.
Future<void> _switchToAgendaView(WidgetTester tester) => _tapPlanViewSegment(
  tester,
  label: _messages(tester).dailyOsNextPlanViewAgenda,
  icon: LottiIcons.list,
);

Future<void> _switchToDayView(WidgetTester tester) => _tapPlanViewSegment(
  tester,
  label: _messages(tester).dailyOsNextPlanViewDay,
  icon: LottiIcons.timeline,
);

Future<void> _switchToActivityView(WidgetTester tester) => _tapPlanViewSegment(
  tester,
  label: _messages(tester).dailyOsNextPlanViewActivity,
  icon: LottiIcons.viewRows,
);

Future<void> _enableArrangeMode(WidgetTester tester) async {
  final toggle = find.byKey(const Key('daily_os_timeline_arrange_toggle'));
  // On a phone the toolbar scrolls with the timeline, which opens at now.
  await tester.ensureVisible(toggle);
  await settleFrames(tester);
  await tester.tap(toggle);
  await settleFrames(tester);
  final moveHandle = find.byKey(const Key('daily_os_move_block_blk-review'));
  expect(moveHandle, findsOneWidget);
  // Back to the block being arranged, not the empty night above it.
  await tester.ensureVisible(moveHandle);
  await settleFrames(tester);
  expect(
    find.byKey(const Key('daily_os_resize_end_blk-review')),
    findsOneWidget,
  );
}

/// Pages the phone timeline to the recorded lane via the controller — a
/// gesture drag is text-scale-dependent (at 2x the same offset no longer
/// crosses the snap threshold and silently leaves the planned lane in
/// frame, producing a duplicate shot).
Future<void> _showRecordedLane(WidgetTester tester) async {
  await withClock(Clock.fixed(_now), () async {
    // The week strip pages too.
    final pageView = tester.widget<PageView>(
      find.descendant(
        of: find.byType(DayTimeline),
        matching: find.byType(PageView),
      ),
    );
    pageView.controller!.jumpToPage(1);
    await settleFrames(tester);
  });
}

Future<void> _openBlockEditor(
  WidgetTester tester, {
  required String blockId,
}) async {
  await withClock(Clock.fixed(_now), () async {
    final editButton = find.byKey(Key('daily_os_edit_block_$blockId'));
    final editCorner = tester.widget<InkWell>(editButton);
    expect(editCorner.onTap, isNotNull);
    editCorner.onTap!();
    await settleFrames(tester);
  });
  expect(
    find.text(_messages(tester).dailyOsNextBlockEditTitle),
    findsOneWidget,
  );
}

/// The time spent on a task in all, and its estimate.
class _TaskProgress extends TaskProgressController {
  new(super.id);

  @override
  Future<TaskProgressState?> build() async {
    final (spent, estimate) = id == manualOrbitalHabitatTaskId
        ? (const Duration(hours: 5, minutes: 40), const Duration(hours: 8))
        : id == manualSardineFuturesTaskId
        ? (const Duration(hours: 3, minutes: 30), const Duration(hours: 3))
        : (const Duration(hours: 2, minutes: 15), Duration.zero);
    return TaskProgressState(progress: spent, estimate: estimate);
  }
}

/// A task-linked block's title as the page shows it: the task's live title
/// from the demo world, not the plan's shorter one.
String _liveTaskTitle(String taskId) =>
    (_manualWorld.entityById(taskId)! as Task).data.title;

/// The agenda folds the finished morning into one row and shows the rest of
/// the day as rows on the same card, with no cover art: the category dot is
/// the row's only mark.
void _expectAgendaRows(WidgetTester tester) {
  expect(
    find.byKey(const ValueKey('daily_os_agenda_done_run')),
    findsOneWidget,
  );
  expect(find.byType(DayAgendaRow), findsNWidgets(3));
  expect(find.byType(CoverArtThumbnail), findsNothing);
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'day-page screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true) '
          'because the real-font loading leaks process-wide.',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);

  setUp(() async {
    _manualWorld = ManualDemoWorld.penguinLogistics();
    final documentsDirectory = Directory.systemTemp.createTempSync(
      'lotti-manual-daily-os-',
    );
    _manualDocumentsDirectory = documentsDirectory;
    await installManualDemoMedia(_manualWorld, documentsDirectory);
    // The sidebar's Time Analysis entry follows the nav service.
    final navService = MockNavService();
    final showTimeAnalysis = ValueNotifier<bool>(false);
    addTearDown(showTimeAnalysis.dispose);
    when(
      () => navService.desktopShowTimeAnalysis,
    ).thenReturn(showTimeAnalysis);
    final mocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<Directory>(documentsDirectory)
          ..registerSingleton<EditorStateService>(MockEditorStateService())
          ..registerSingleton<NavService>(navService);
      },
    );
    // The day's events, one of them completed, and one of the day before that
    // still waits for its report.
    final events = [
      for (final (id, title, from, status) in [
        (
          'rehearsal',
          _t('Launch-day rehearsal', 'Generalprobe für den Start'),
          _day.subtract(const Duration(hours: 6)),
          EventStatus.planned,
        ),
        (
          'breakfast',
          _t('Sardine breakfast', 'Sardinenfrühstück'),
          _at(8),
          EventStatus.completed,
        ),
        (
          'walk',
          _t('Walk along the ice shelf', 'Spaziergang am Schelfeis'),
          _at(18),
          EventStatus.planned,
        ),
      ])
        JournalEvent(
          meta: Metadata(
            id: id,
            createdAt: from,
            updatedAt: from,
            dateFrom: from,
            dateTo: from.add(const Duration(hours: 1)),
            categoryId: _health.id,
          ),
          data: EventData(title: title, stars: 0, status: status),
        ),
    ];
    when(
      () => mocks.journalDb.getEventsBetween(any(), any()),
    ).thenAnswer((_) async => events);
    when(
      () => mocks.journalDb.journalEntityById(any()),
    ).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as String;
      final entity = _manualWorld.entityById(id);
      final categoryId = _taskCategories[id];
      return switch (entity) {
        final Task task when categoryId != null => task.copyWith(
          meta: task.meta.copyWith(categoryId: categoryId),
        ),
        _ => entity ?? events.where((e) => e.meta.id == id).firstOrNull,
      };
    });
    // What the planner's opener lists: the two due tasks still open.
    when(() => mocks.journalDb.getTasksDueOn(any())).thenAnswer(
      (_) async => [
        for (final id in [
          manualPenguinPassengerTaskId,
          manualSardineCargoTaskId,
        ])
          if (_manualWorld.entityById(id) case final Task task)
            task.copyWith(data: task.data.copyWith(due: _day)),
      ],
    );
    // What the day had due, from three categories: two tasks still open,
    // one done.
    when(() => mocks.journalDb.getTasksDueOnAnyStatus(any())).thenAnswer(
      (_) async => [
        for (final (id, priority, done) in [
          (manualPenguinPassengerTaskId, TaskPriority.p0Urgent, false),
          (manualSardineCargoTaskId, TaskPriority.p1High, false),
          (manualLaunchReviewTaskId, TaskPriority.p2Medium, true),
        ])
          if (_manualWorld.entityById(id) case final Task task)
            task.copyWith(
              data: task.data.copyWith(
                priority: priority,
                due: _day,
                status: done
                    ? TaskStatus.done(
                        id: 'due-$id',
                        createdAt: _at(11),
                        utcOffset: 0,
                      )
                    : TaskStatus.open(
                        id: 'due-$id',
                        createdAt: _at(8),
                        utcOffset: 0,
                      ),
              ),
            ),
      ],
    );
    final humanMaintenance = _manualWorld.category.copyWith(
      id: _health.id,
      name: _health.name,
      color: '#${_health.colorHex}',
      favorite: false,
    );
    when(() => mocks.journalDb.getCategoryById(any())).thenAnswer((
      invocation,
    ) async {
      final id = invocation.positionalArguments.first as String;
      return [
        ..._manualWorld.categories,
        humanMaintenance,
      ].where((c) => c.id == id).firstOrNull;
    });
  });

  tearDown(() async {
    await tearDownTestGetIt();
    final documentsDirectory = _manualDocumentsDirectory;
    _manualDocumentsDirectory = null;
    if (documentsDirectory?.existsSync() ?? false) {
      documentsDirectory!.deleteSync(recursive: true);
    }
  });

  for (final device in [miniDevice, proDevice, desktopDevice]) {
    testWidgets('${device.name} agenda — dark', (tester) async {
      await _pumpDayPage(
        tester,
        device: device,
        showPlannerReview: false,
      );
      await _switchToAgendaView(tester);
      expect(find.byType(AgendaView), findsOneWidget);
      _expectAgendaRows(tester);
      await captureScreenshot(tester, 'day_${device.name}_01_agenda_dark');
    });

    testWidgets('${device.name} timeline — dark', (tester) async {
      await _pumpDayPage(tester, device: device);
      await _switchToDayView(tester);
      expect(find.byType(DayTimeline), findsOneWidget);
      await captureScreenshot(tester, 'day_${device.name}_02_timeline_dark');
    });
  }

  // On a phone the summary scrolls with the timeline: at the top it heads
  // the day, above the lanes' toolbar.
  testWidgets('mini timeline scrolled to the top — dark', (tester) async {
    await _pumpDayPage(tester, device: miniDevice);
    await _switchToDayView(tester);
    final scroll = tester.widget<SingleChildScrollView>(
      find.byKey(const Key('daily_os_timeline_scroll')),
    );
    scroll.controller!.jumpTo(0);
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const Key('daily_os_timeline_scroll')),
        matching: find.byType(DayBriefingStrip),
      ),
      findsOneWidget,
    );
    await captureScreenshot(tester, 'day_mini_02b_timeline_top_dark');
  });

  // The day briefing on the page: as it was just written, two hours later,
  // with only what is left, and with one goal unfolded.
  for (final (device, brightness) in [
    (desktopDevice, Brightness.dark),
    (desktopDevice, Brightness.light),
    (proDevice, Brightness.dark),
    (proDevice, Brightness.light),
  ]) {
    for (final state in ['written', 'outdated', 'left', 'large']) {
      testWidgets('${device.name} day briefing $state — ${brightness.name}', (
        tester,
      ) async {
        await _pumpDayPage(
          tester,
          device: device,
          brightness: brightness,
          companion: true,
          briefingWrittenAt: state == 'outdated' ? _at(12) : _now,
          textScale: state == 'large' ? 2 : 1,
        );
        await _switchToAgendaView(tester);
        await withClock(Clock.fixed(_now), () async {
          if (state == 'left') {
            await tester.tap(
              find.text(_messages(tester).dailyOsNextAgendaShowLeft).first,
            );
          }
          await tester.tap(find.byKey(const ValueKey('day_briefing_button')));
          await settleFrames(tester);
          expect(find.byKey(const ValueKey('day_briefing_lead')), findsOne);
          expect(
            find.byKey(const ValueKey('day_briefing_outdated')),
            state == 'outdated' ? findsOne : findsNothing,
          );
          if (state == 'large') {
            await Scrollable.ensureVisible(
              tester.element(find.byKey(const ValueKey('day_briefing_lead'))),
            );
            await settleFrames(tester);
          }
          final name = '${device.name}_briefing_${state}_${brightness.name}';
          await captureScreenshot(tester, 'day_$name');
        });
      });
    }
  }

  for (final (device, brightness) in [
    (proDevice, Brightness.dark),
    (miniDevice, Brightness.light),
    (desktopDevice, Brightness.dark),
    (desktopDevice, Brightness.light),
  ]) {
    testWidgets('${device.name} timeline with the companion — '
        '${brightness.name}', (tester) async {
      await _pumpDayPage(
        tester,
        device: device,
        brightness: brightness,
        companion: true,
      );
      await _switchToDayView(tester);
      expect(find.byType(DayBriefingCompanion), findsOneWidget);
      await captureScreenshot(
        tester,
        'day_${device.name}_companion_timeline_${brightness.name}',
      );
    });
  }

  testWidgets('mini timeline recorded lane — dark', (tester) async {
    await _pumpDayPage(tester, device: miniDevice);
    await _switchToDayView(tester);
    // Mobile timeline pages between planned and recorded lanes.
    await _showRecordedLane(tester);
    await captureScreenshot(tester, 'day_mini_03_timeline_recorded_dark');
  });

  for (final brightness in [Brightness.dark, Brightness.light]) {
    final theme = brightness == Brightness.dark ? 'dark' : 'light';

    testWidgets('desktop timeline overlapping sessions — $theme', (
      tester,
    ) async {
      await _pumpDayPage(
        tester,
        device: desktopDevice,
        brightness: brightness,
        actualBlocks: _overlappingActuals(),
      );
      await _switchToDayView(tester);
      expect(find.byType(DayTimeline), findsOneWidget);
      await captureScreenshot(
        tester,
        'day_desktop_08_timeline_overlaps_$theme',
      );
    });

    testWidgets('mini timeline recorded lane overlapping sessions — $theme', (
      tester,
    ) async {
      await _pumpDayPage(
        tester,
        device: miniDevice,
        brightness: brightness,
        actualBlocks: _overlappingActuals(),
      );
      await _switchToDayView(tester);
      await _showRecordedLane(tester);
      await captureScreenshot(tester, 'day_mini_08_timeline_overlaps_$theme');
    });
  }

  testWidgets('pro timeline arrange mode — dark', (tester) async {
    await _pumpDayPage(tester, device: proDevice);
    await _switchToDayView(tester);
    await _enableArrangeMode(tester);
    await captureScreenshot(tester, 'day_pro_03_timeline_arrange_dark');
  });

  testWidgets('desktop timeline arrange mode — dark', (tester) async {
    await _pumpDayPage(tester, device: desktopDevice);
    await _switchToDayView(tester);
    await _enableArrangeMode(tester);
    await captureScreenshot(tester, 'day_desktop_05_timeline_arrange_dark');
  });

  testWidgets('desktop activity recovery — dark', (tester) async {
    await _pumpDayPage(
      tester,
      device: desktopDevice,
      activityEntries: _activityEntries(),
    );
    await _switchToActivityView(tester);
    final messages = _messages(tester);
    expect(
      find.text(messages.dailyOsNextActivityWaitingForNetwork),
      findsOneWidget,
    );
    expect(find.text(messages.dailyOsNextActivityRetry), findsOneWidget);
    expect(find.text(messages.dailyOsNextActivityUseToRefine), findsOneWidget);
    await captureScreenshot(tester, 'daily_os_activity_desktop_dark');
  });

  testWidgets('pro block editor overview — dark', (tester) async {
    await _pumpDayPage(tester, device: proDevice);
    await _switchToDayView(tester);
    await _openBlockEditor(tester, blockId: 'blk-slides');
    expect(find.text(_liveTaskTitle(manualFishFeederTaskId)), findsWidgets);
    expect(
      find.text(_messages(tester).dailyOsNextBlockEditTimeLabel),
      findsOneWidget,
    );
    await captureScreenshot(tester, 'day_pro_04_block_edit_overview_dark');
  });

  testWidgets('pro block editor start and end — dark', (tester) async {
    await _pumpDayPage(tester, device: proDevice);
    await _switchToDayView(tester);
    await _openBlockEditor(tester, blockId: 'blk-slides');
    final timeField = tester
        .widgetList<SettingsPickerField>(find.byType(SettingsPickerField))
        .singleWhere(
          (field) =>
              field.label == _messages(tester).dailyOsNextBlockEditTimeLabel,
        );
    timeField.onTap();
    await settleFrames(tester);
    expect(find.byType(DesignSystemTimeWheel), findsNWidgets(2));
    await captureScreenshot(tester, 'day_pro_05_block_edit_time_dark');
  });

  testWidgets('pro linked-task block editor — dark', (tester) async {
    await _pumpDayPage(tester, device: proDevice);
    await _switchToDayView(tester);
    await _openBlockEditor(tester, blockId: 'blk-deep');
    expect(
      find.text(_messages(tester).dailyOsNextBlockEditOpenTask),
      findsOneWidget,
    );
    // The task owns its title: the editor shows it, but not in a field. (The
    // page's own composer stays mounted behind the modal.)
    final title = _liveTaskTitle(manualOrbitalHabitatTaskId);
    expect(find.text(title), findsWidgets);
    expect(find.widgetWithText(TextField, title), findsNothing);
    await captureScreenshot(tester, 'day_pro_06_block_edit_linked_dark');
  });

  testWidgets('mini agenda — light', (tester) async {
    await _pumpDayPage(
      tester,
      device: miniDevice,
      brightness: Brightness.light,
      showPlannerReview: false,
    );
    await _switchToAgendaView(tester);
    expect(find.byType(AgendaView), findsOneWidget);
    _expectAgendaRows(tester);
    await captureScreenshot(tester, 'day_mini_04_agenda_light');
  });

  testWidgets('desktop agenda — light', (tester) async {
    await _pumpDayPage(
      tester,
      device: desktopDevice,
      brightness: Brightness.light,
      showPlannerReview: false,
    );
    await _switchToAgendaView(tester);
    expect(find.byType(AgendaView), findsOneWidget);
    _expectAgendaRows(tester);
    await captureScreenshot(tester, 'day_desktop_03_agenda_light');
  });

  for (final device in [proDevice, desktopDevice]) {
    for (final brightness in Brightness.values) {
      testWidgets('${device.name} agenda events — ${brightness.name}', (
        tester,
      ) async {
        await _pumpDayPage(
          tester,
          device: device,
          brightness: brightness,
          showPlannerReview: false,
        );
        await _switchToAgendaView(tester);
        await withClock(Clock.fixed(_now), () async {
          // Down to what follows the plan, with the goals at the bottom.
          await Scrollable.ensureVisible(
            tester.element(find.byKey(const ValueKey('daily_os_agenda_goals'))),
            alignment: 0.8,
          );
          await settleFrames(tester);
        });
        expect(
          find.byKey(const ValueKey('daily_os_agenda_events')),
          findsOneWidget,
        );
        await captureScreenshot(
          tester,
          'day_${device.name}_09_agenda_events_${brightness.name}',
        );
      });
    }
  }

  // Only what is left, and the time spent at the foot of the Agenda.
  for (final device in [proDevice, desktopDevice]) {
    for (final brightness in Brightness.values) {
      final name = '${device.name}_${brightness.name}';
      testWidgets('agenda left — $name', (tester) async {
        await _pumpDayPage(
          tester,
          device: device,
          brightness: brightness,
          showPlannerReview: false,
        );
        await _switchToAgendaView(tester);
        await withClock(Clock.fixed(_now), () async {
          await tester.tap(
            find.text(_messages(tester).dailyOsNextAgendaShowLeft).first,
          );
          await settleFrames(tester);
          expect(
            find.byKey(const ValueKey('daily_os_agenda_done_run')),
            findsNothing,
          );
          await captureScreenshot(tester, 'day_13_agenda_left_$name');

          await Scrollable.ensureVisible(
            tester.element(find.byKey(const Key('daily_os_task_totals_card'))),
            alignment: 0.7,
          );
          await settleFrames(tester);
          await captureScreenshot(tester, 'day_14_agenda_time_$name');
        });
      });
    }
  }

  // A block that names itself, and the evening's walk on the Agenda.
  for (final device in [proDevice, desktopDevice]) {
    for (final brightness in Brightness.values) {
      final name = '${device.name}_${brightness.name}';
      testWidgets('walk block editor — $name', (tester) async {
        await _pumpDayPage(
          tester,
          device: device,
          brightness: brightness,
          plan: _walkPlan(),
          showPlannerReview: false,
        );
        await _switchToDayView(tester);
        await _openBlockEditor(tester, blockId: 'blk-walk');
        final messages = _messages(tester);
        expect(find.text(messages.dailyOsNextBlockLinkEvent), findsOneWidget);
        expect(find.text(messages.dailyOsNextBlockUnlinkEvent), findsNothing);
        await captureScreenshot(tester, 'day_10_walk_block_editor_$name');
      });

      testWidgets('walk event block editor — $name', (tester) async {
        await _pumpDayPage(
          tester,
          device: device,
          brightness: brightness,
          plan: _walkPlan(eventId: 'walk'),
          showPlannerReview: false,
        );
        await _switchToDayView(tester);
        await _openBlockEditor(tester, blockId: 'blk-walk');
        final messages = _messages(tester);
        expect(find.text(messages.dailyOsNextBlockUnlinkEvent), findsOneWidget);
        expect(
          find.widgetWithText(
            TextField,
            _t('Walk along the ice shelf', 'Spaziergang am Schelfeis'),
          ),
          findsNothing,
        );
        await captureScreenshot(tester, 'day_12_walk_event_editor_$name');
      });

      testWidgets('walk agenda — $name', (tester) async {
        await _pumpDayPage(
          tester,
          device: device,
          brightness: brightness,
          plan: _walkPlan(eventId: 'walk'),
          showPlannerReview: false,
        );
        await _switchToAgendaView(tester);
        await Scrollable.ensureVisible(
          tester.element(find.byKey(const ValueKey('daily_os_agenda_events'))),
          alignment: 0.8,
        );
        await settleFrames(tester);
        // Listed under Plan and not a second time under Events.
        final walk = find.text(
          _t('Walk along the ice shelf', 'Spaziergang am Schelfeis'),
        );
        expect(walk, findsOneWidget);
        await captureScreenshot(tester, 'day_11_walk_agenda_$name');
      });
    }
  }

  testWidgets('mini timeline — light', (tester) async {
    await _pumpDayPage(
      tester,
      device: miniDevice,
      brightness: Brightness.light,
    );
    await _switchToDayView(tester);
    expect(find.byType(DayTimeline), findsOneWidget);
    await captureScreenshot(tester, 'day_mini_05_timeline_light');
  });

  testWidgets('desktop timeline — light', (tester) async {
    await _pumpDayPage(
      tester,
      device: desktopDevice,
      brightness: Brightness.light,
    );
    await _switchToDayView(tester);
    expect(find.byType(DayTimeline), findsOneWidget);
    await captureScreenshot(tester, 'day_desktop_04_timeline_light');
  });

  testWidgets('pro timeline arrange mode — light', (tester) async {
    await _pumpDayPage(
      tester,
      device: proDevice,
      brightness: Brightness.light,
    );
    await _switchToDayView(tester);
    await _enableArrangeMode(tester);
    await captureScreenshot(tester, 'day_pro_07_timeline_arrange_light');
  });

  testWidgets('desktop timeline arrange mode — light', (tester) async {
    await _pumpDayPage(
      tester,
      device: desktopDevice,
      brightness: Brightness.light,
    );
    await _switchToDayView(tester);
    await _enableArrangeMode(tester);
    await captureScreenshot(tester, 'day_desktop_06_timeline_arrange_light');
  });

  for (final deviceCase in [
    (device: proDevice, viewport: 'mobile'),
    (device: desktopDevice, viewport: 'desktop'),
  ]) {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final theme = brightness.name;

      // The day's planning chat, answered: the planner drafted the day
      // from the words, and the draft waits on its card to be saved,
      // outlined on the day beside it.
      testWidgets(
        'manual daily OS planner chat ${deviceCase.viewport} — $theme',
        (tester) async {
          await _pumpDayPage(
            tester,
            device: deviceCase.device,
            brightness: brightness,
            hasPlan: false,
            drafting: true,
            chat: _draftChat,
          );
          expect(find.byType(DayPlanCard), findsOneWidget);
          await tester.pump(const Duration(seconds: 3));
          await captureScreenshot(
            tester,
            'daily_os_planner_chat_${deviceCase.viewport}_$theme',
          );
        },
      );

      // The chat as it opens: on a planned day nothing was said about yet,
      // and on one whose morning was talked through but went another way.
      for (final (name, chat, missed) in [
        ('opening', const <AgentChatMessage>[], false),
        ('missed', _draftChat, true),
      ]) {
        testWidgets(
          'daily OS planner $name ${deviceCase.viewport} — $theme',
          (tester) async {
            await _pumpDayPage(
              tester,
              device: deviceCase.device,
              brightness: brightness,
              companion: true,
              showPlannerReview: false,
              chat: chat,
              plan: missed ? _missedPlan() : null,
              proposesChanges: false,
            );
            if (deviceCase.viewport == 'desktop' && missed) {
              await _switchToAgendaView(tester);
              await tester.ensureVisible(
                find.byKey(const ValueKey('ag-email')),
              );
              await settleFrames(tester);
            }
            await tester.pump(const Duration(seconds: 3));
            expect(find.byType(DayPlannerBriefing), findsOneWidget);
            expect(
              find.byType(DayPlannerMissedWork),
              missed ? findsOneWidget : findsNothing,
            );
            await captureScreenshot(
              tester,
              'daily_os_planner_${name}_${deviceCase.viewport}_$theme',
            );
          },
        );
      }

      // A goal that is behind: offered a place while the day has room, and
      // under a conversation once its plan is saved.
      for (final (name, chat, full) in [
        ('goal', const <AgentChatMessage>[], false),
        ('goal_full', const <AgentChatMessage>[], true),
        ('goal_thread', _savedChat, false),
      ]) {
        testWidgets(
          'daily OS planner $name ${deviceCase.viewport} — $theme',
          (tester) async {
            await _pumpDayPage(
              tester,
              device: deviceCase.device,
              brightness: brightness,
              companion: true,
              showPlannerReview: false,
              chat: chat,
              plan: full ? null : _roomyPlan(),
              proposesChanges: false,
              goalBehind: true,
            );
            await tester.pump(const Duration(seconds: 3));
            expect(find.byType(DayPlannerGoalOffer), findsOneWidget);
            expect(
              find.byKey(const Key('day_planner_goal_yes')),
              full ? findsNothing : findsOneWidget,
            );
            await captureScreenshot(
              tester,
              'daily_os_planner_${name}_${deviceCase.viewport}_$theme',
            );
          },
        );
      }

      // A draft that knows when the user leaves: a row like any other, which
      // does not stretch the day's timeline to midnight.
      testWidgets(
        'daily OS planner leaving ${deviceCase.viewport} — $theme',
        (tester) async {
          await _pumpDayPage(
            tester,
            device: deviceCase.device,
            brightness: brightness,
            hasPlan: false,
            drafting: true,
            leaving: true,
            chat: _draftChat,
          );
          await tester.pump(const Duration(seconds: 3));
          expect(
            find.descendant(
              of: find.byType(DayPlanCard),
              matching: find.text(_t('Leaving', 'Feierabend')),
            ),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'daily_os_planner_leaving_${deviceCase.viewport}_$theme',
          );
        },
      );

      // A change asked of the live day: the planner's proposal waits
      // in its reply, one card with a row per move.
      testWidgets(
        'manual daily OS plan change ${deviceCase.viewport} — $theme',
        (tester) async {
          await _pumpDayPage(
            tester,
            device: deviceCase.device,
            brightness: brightness,
            showPlannerReview: false,
            chat: _changeChat,
          );
          // Not a count: longer languages push the older card out of the
          // thread's built range.
          expect(find.byType(DayPlanCard), findsWidgets);
          // The reply's proposal cards land a frame after the thread; the
          // chat glides down to them at reading pace — let it arrive.
          await tester.pump(const Duration(seconds: 3));
          await captureScreenshot(
            tester,
            'daily_os_plan_change_${deviceCase.viewport}_$theme',
          );
        },
      );

      testWidgets(
        'manual daily OS block editor ${deviceCase.viewport} — $theme',
        (tester) async {
          await _pumpDayPage(
            tester,
            device: deviceCase.device,
            brightness: brightness,
          );
          await _switchToDayView(tester);
          await _openBlockEditor(tester, blockId: 'blk-slides');
          expect(
            find.text(_liveTaskTitle(manualFishFeederTaskId)),
            findsWidgets,
          );
          expect(
            find.text(_messages(tester).dailyOsNextBlockEditTimeLabel),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'daily_os_block_editor_${deviceCase.viewport}_$theme',
          );
        },
      );
    }
  }

  // The day page redesign's review set (docs/implementation_plans/
  // 2026-11-10_daily_os_day_page_redesign.md): the page as the root mounts
  // it, on all three tabs and a day without a plan, at phone and desktop
  // width in both themes. Re-captured unchanged after every phase so the
  // before/after pairs frame the same day.
  for (final deviceCase in [
    (device: proDevice, viewport: 'mobile'),
    (device: desktopDevice, viewport: 'desktop'),
  ]) {
    for (final brightness in Brightness.values) {
      for (final surface in _RedesignSurface.values) {
        final name =
            'day_redesign_${surface.name}_${deviceCase.viewport}_'
            '${brightness.name}';
        testWidgets(name, (tester) async {
          await _pumpDayPage(
            tester,
            device: deviceCase.device,
            brightness: brightness,
            hasPlan: surface != _RedesignSurface.agendaNoPlan,
            activityEntries: surface == _RedesignSurface.activity
                ? _activityEntries()
                : const [],
          );
          switch (surface) {
            case _RedesignSurface.agenda:
              await _switchToAgendaView(tester);
              expect(find.byType(AgendaView), findsOneWidget);
              _expectAgendaRows(tester);
            case _RedesignSurface.agendaNoPlan:
              await _switchToAgendaView(tester);
              // The Agenda's one row starts the check-in; the day's due
              // tasks and its time per task follow it.
              expect(
                find.byKey(const Key('daily_os_agenda_start_check_in')),
                findsOneWidget,
              );
              expect(
                find.byKey(const Key('daily_os_task_totals_card')),
                findsOneWidget,
              );
            case _RedesignSurface.agendaGoals:
              // Scrolled to the goals, the achieved one unfolded.
              await _switchToAgendaView(tester);
              final goals = find.byKey(const ValueKey('daily_os_agenda_goals'));
              await tester.ensureVisible(goals);
              await tester.pump(const Duration(milliseconds: 300));
              await tester.tap(
                find.descendant(
                  of: goals,
                  matching: find.byKey(
                    const ValueKey('daily_os_agenda_done_fold'),
                  ),
                ),
              );
              await tester.pump(const Duration(milliseconds: 300));
              expect(
                find.text('Journal about the colony move'),
                findsOneWidget,
              );
            case _RedesignSurface.day:
              await _switchToDayView(tester);
              expect(find.byType(DayTimeline), findsOneWidget);
            case _RedesignSurface.activity:
              await _switchToActivityView(tester);
              expect(find.byType(DayActivityView), findsOneWidget);
              expect(
                find.text(_messages(tester).dailyOsNextActivityRetry),
                findsOneWidget,
              );
          }
          await captureScreenshot(tester, name);
        });
      }
    }
  }

  testWidgets('mini agenda — dark, 1.3x text', (tester) async {
    await _pumpDayPage(tester, device: miniDevice, textScale: 1.3);
    await _switchToAgendaView(tester);
    expect(find.byType(AgendaView), findsOneWidget);
    await captureScreenshot(tester, 'day_mini_06_agenda_dark_ts13');
  });

  // 2.0x — the upper end of common accessibility text sizes.
  testWidgets('mini agenda — dark, 2.0x text', (tester) async {
    await _pumpDayPage(tester, device: miniDevice, textScale: 2);
    await _switchToAgendaView(tester);
    expect(find.byType(AgendaView), findsOneWidget);
    await captureScreenshot(tester, 'day_mini_07_agenda_dark_ts20');
  });

  // Every list of the page, at the usual size and at that one.
  for (final (brightness, size, textScale) in [
    for (final brightness in Brightness.values) ...[
      (brightness, 'usual', 1.0),
      (brightness, 'large', 2.0),
    ],
  ]) {
    testWidgets('pro lists — ${brightness.name}, ${textScale}x text', (
      tester,
    ) async {
      await _pumpDayPage(
        tester,
        device: proDevice,
        brightness: brightness,
        textScale: textScale,
        activityEntries: _activityEntries(),
        log: [
          DayLogEntry(
            logTime('inspect', _at(9, 5), minutes: 93),
            task: JournalEntity.task(
              meta: logMeta('inspect-task', _at(9)),
              data: TestTaskFactory.create(
                title: 'Inspect orbital penguin habitat before the launch',
              ).data,
            ) as Task,
          ),
          DayLogEntry(
            logNote('note', _at(11), 'The airlock squeaks. It may be a fish.'),
          ),
        ],
      );
      await _switchToAgendaView(tester);
      for (final (name, list) in [
        ('summary', find.byType(DayAgendaSummary)),
        ('plan', find.byType(DayAgendaRow)),
        ('events', find.byType(DayEventsSection)),
        ('goals', find.byType(DayGoalsSection)),
        ('spent', find.byType(DayTaskTotalsCard)),
      ]) {
        await tester.scrollUntilVisible(
          list.first,
          200,
          scrollable: find
              .descendant(
                of: find.byType(AgendaView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await Scrollable.ensureVisible(tester.element(list.first));
        await settleFrames(tester);
        await captureScreenshot(
          tester,
          'day_pro_${size}_${name}_${brightness.name}',
        );
      }
      await _switchToActivityView(tester);
      final words = find.text(
        _activityEntries().first.processingJob!.resultTranscript!,
      );
      await tester.scrollUntilVisible(
        words,
        200,
        scrollable: find
            .descendant(
              of: find.byType(DayActivityView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(tester.element(words), alignment: 0.3);
      await settleFrames(tester);
      expect(words, findsOneWidget);
      await captureScreenshot(
        tester,
        'day_pro_${size}_activity_${brightness.name}',
      );

      await _tapPlanViewSegment(
        tester,
        label: _messages(tester).dailyOsNextPlanViewMap,
        icon: LottiIcons.map,
      );
      final inspected = find.text(
        'Inspect orbital penguin habitat before the launch',
      );
      await tester.scrollUntilVisible(
        inspected,
        200,
        scrollable: find
            .descendant(
              of: find.byType(DayLogView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(tester.element(inspected), alignment: 0.3);
      await settleFrames(tester);
      expect(inspected, findsOneWidget);
      await captureScreenshot(tester, 'day_pro_${size}_log_${brightness.name}');
    });
  }

  testWidgets('mini planner chat opening — dark, 2.0x text', (tester) async {
    await _pumpDayPage(
      tester,
      device: miniDevice,
      textScale: 2,
      companion: true,
      showPlannerReview: false,
      proposesChanges: false,
      chat: const [],
    );
    expect(find.byType(DayPlannerBriefing), findsOneWidget);
    expect(find.byKey(const Key('day_planner_opener_leave')), findsOneWidget);
    await captureScreenshot(tester, 'daily_os_planner_opening_mini_ts20');
  });

  testWidgets('mini planner goal behind — dark, 2.0x text', (tester) async {
    await _pumpDayPage(
      tester,
      device: miniDevice,
      textScale: 2,
      companion: true,
      showPlannerReview: false,
      proposesChanges: false,
      chat: const [],
      plan: _roomyPlan(),
      goalBehind: true,
    );
    expect(find.byType(DayPlannerGoalOffer), findsOneWidget);
    await captureScreenshot(tester, 'daily_os_planner_goal_mini_ts20');
  });

  testWidgets('mini timeline — dark, 2.0x text', (tester) async {
    await _pumpDayPage(tester, device: miniDevice, textScale: 2);
    await _switchToDayView(tester);
    await captureScreenshot(tester, 'day_mini_08_timeline_dark_ts20');
  });

  testWidgets('mini timeline recorded lane — dark, 2.0x text', (
    tester,
  ) async {
    await _pumpDayPage(tester, device: miniDevice, textScale: 2);
    await _switchToDayView(tester);
    await _showRecordedLane(tester);
    await captureScreenshot(tester, 'day_mini_09_timeline_recorded_ts20');
  });

  // The week row, on today and, two days later, on a day that is not today.
  for (final (device, scale) in [
    (proDevice, 1.0),
    (proDevice, 2.0),
    (desktopDevice, 1.0),
  ]) {
    for (final brightness in Brightness.values) {
      for (final day in ['today', 'other']) {
        final name = '${device.name}_${brightness.name}_${scale}x_$day';
        testWidgets('week row — $name', (tester) async {
          await _pumpDayPage(
            tester,
            device: device,
            brightness: brightness,
            textScale: scale,
            showPlannerReview: false,
            proposesChanges: false,
            now: day == 'today' ? _now : _now.add(const Duration(days: 2)),
          );
          final strip = find.byType(DayWeekStrip);
          final selected = tester.widget<DayWeekStrip>(strip).selected;
          expect(DateUtils.isSameDay(selected, _now), isTrue);
          expect(
            find.byKey(const Key('daily_os_week_strip_today_dot')),
            day == 'today' ? findsNothing : findsOneWidget,
          );
          await captureScreenshot(tester, 'day_week_$name');
          if (device != proDevice || day != 'today') return;
          // Halfway to the next week, the finger still down.
          final swipe = await tester.startGesture(tester.getCenter(strip));
          for (var i = 0; i < 10; i++) {
            await swipe.moveBy(const Offset(-20, 0));
            await tester.pump(const Duration(milliseconds: 20));
          }
          final pager = tester.widget<PageView>(
            find.descendant(of: strip, matching: find.byType(PageView)),
          );
          expect(pager.controller!.page! % 1, inExclusiveRange(0.2, 0.8));
          expect(tester.widget<DayWeekStrip>(strip).selected, selected);
          await captureScreenshot(tester, 'day_week_${name}_swipe');
          await swipe.cancel();
          await settleFrames(tester);
        });
      }
    }
  }
}
