import 'package:lotti/database/database.dart';
import 'package:lotti/services/logging_domains.dart';
import 'package:lotti/utils/consts.dart';

Future<void> initConfigFlags(
  JournalDb db, {
  required bool inMemoryDatabase,
}) async {
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: privateFlag,
      description: 'Show private entries?',
      status: true,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableMatrixFlag,
      description: 'Enable Matrix Sync',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableTooltipFlag,
      description: 'Enable Tooltips',
      status: true,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableAiStreamingFlag,
      description: 'Enable AI streaming responses?',
      status: true,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableQueryChatFlag,
      description: 'Enable task, project and category chat?',
      status: true,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableAiSummaryTtsFlag,
      description: 'Enable local AI summary playback?',
      status: true,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableCompanionFlag,
      description: 'Show the companion character beside spoken summaries?',
      status: true,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableFrontAgentFlag,
      description:
          'Enable the companion chat: ask anything, she finds who knows?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableHomeWidgetsFlag,
      description: 'Enable home screen widgets?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: homeWidgetTitlesFlag,
      description: 'Show task titles in home screen widgets?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableVoiceNoteInboxFlag,
      description: 'List voice notes without a task in the bell?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: recordLocationFlag,
      description: 'Record geolocation?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: resendAttachments,
      description: 'Resend Attachments',
      status: false,
    ),
  );

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableLoggingFlag,
      description: 'Enable logging?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableNotificationsFlag,
      description: 'Enable notifications?',
      status: false,
    ),
  );
  // The per-kind notification preferences default to on: they narrow what
  // `enable_notifications` lets through, and a user who switches that on has
  // asked for alerts, not for a second round of opting in.
  for (final (name, description) in const [
    (notifyTaskSuggestionsFlag, 'Notify about task suggestions?'),
    (notifyCheckInRemindersFlag, 'Notify about check-in reminders?'),
    (notifyGoalAlertsFlag, 'Notify when a goal slips?'),
    (notifyHabitRemindersFlag, 'Notify with habit reminders?'),
    (notifyHabitAutoCompletionsFlag, 'Notify about auto-completed habits?'),
    (notifySyncConflictsFlag, 'Notify about sync conflicts?'),
    (showTaskBadgeFlag, 'Show the task count on the app icon?'),
  ]) {
    await db.insertFlagIfNotExists(
      ConfigFlag(name: name, description: description, status: true),
    );
  }
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: notifyAgentCopyFlag,
      // Off by default: the agent's banner copy can carry details, and an
      // alert lands on the lock screen (ADR 0039 Decision 6 stands until the
      // user says otherwise).
      description: "Word alerts in the agent's own words?",
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableHabitsPageFlag,
      description: 'Enable Habits Page?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableDashboardsPageFlag,
      description: 'Enable Dashboards Page?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableUnifiedGoalsFlag,
      description: 'Enable unified Goals page?',
      status: true,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableDailyOsPageFlag,
      description: 'Enable DailyOS Page?',
      status: true,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableEventsFlag,
      description: 'Enable Events?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableRelationshipsFlag,
      description: 'Enable People Page?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableSessionRatingsFlag,
      description: 'Enable session ratings?',
      status: false,
    ),
  );

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableProjectsFlag,
      description: 'Enable Projects?',
      status: false,
    ),
  );

  // One toggle per logging domain. Flag names for sync / agentRuntime /
  // agentWorkflow deliberately match the historical log_sync /
  // log_agent_runtime / log_agent_workflow flags so existing preferences
  // survive. Errors are always logged regardless of these flags.
  for (final domain in LogDomain.values) {
    await db.insertFlagIfNotExists(
      ConfigFlag(
        name: domain.flagName,
        description: 'Log ${domain.label}',
        status: domain.defaultEnabled,
      ),
    );
  }

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: logSlowQueriesFlag,
      description: 'Log slow database queries',
      status: false,
    ),
  );

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableWhatsNewFlag,
      description: "Enable What's New feature?",
      status: false,
    ),
  );

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: dailyOsOnboardingEnabledFlag,
      // Dark launch: the Daily OS surface remains available, but its coaching
      // walkthrough stays opt-in until production testing concludes. Its gate
      // still sequences behind FTUE and requires a resolvable planner route.
      description: 'Enable the Daily OS onboarding walkthrough?',
      status: false,
    ),
  );

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableTaskDocumentsFlag,
      description: 'Enable task documents?',
      status: true,
    ),
  );
  await _turnOnUnlessChosen(db);

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableForkHealingFlag,
      description: 'Enable agent fork healing?',
      status: false,
    ),
  );

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableTimeTunnelFlag,
      description: 'Enable the time tunnel?',
      status: false,
    ),
  );

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableYearInSpaceFlag,
      description: 'Enable the year in space?',
      status: false,
    ),
  );

  // No additional flags for label guardrails: always-on behavior.

  for (final flagName in retiredConfigFlags) {
    await db.deleteConfigFlag(flagName);
  }
}

/// Flags that older builds seeded off and that are on by default now: task
/// documents (ADR 0190), Goals, the companion, read-aloud and the Day page,
/// which the goal coaching is made of (ADR 0197), and the task chat
/// (ADR 0237).
const defaultOnSinceSeededOff = <String>[
  enableTaskDocumentsFlag,
  enableUnifiedGoalsFlag,
  enableCompanionFlag,
  enableAiSummaryTtsFlag,
  enableDailyOsPageFlag,
  enableQueryChatFlag,
];

/// An install that seeded one of [defaultOnSinceSeededOff] off still holds
/// that `false`, which seeding never overwrites, so it is turned on here —
/// but only while no version stamps it: a stamp means someone set it, here
/// or on a synced device, and their choice stays. The write stamps it, so
/// this runs once per flag.
Future<void> _turnOnUnlessChosen(JournalDb db) async {
  Set<String>? stamped;
  for (final name in defaultOnSinceSeededOff) {
    final flag = await db.getConfigFlagByName(name);
    if (flag == null || flag.status) continue;
    // Read only when a flag is off, which on most starts none is.
    stamped ??= {
      for (final row in await db.stampedConfigFlags()) row.flag.name,
    };
    if (stamped.contains(name)) continue;
    await db.upsertConfigFlag(flag.copyWith(status: true));
  }
}

/// Flags the app no longer defines, deleted from existing installs on start.
///
/// This is storage cleanup, not a fix for a visible toggle: the settings
/// pages render only the names `config_flag_placement.dart` assigns them, so a
/// row the app has stopped defining is already invisible there. Deleting a flag's
/// `insertFlagIfNotExists` call stops *new* installs from getting the row, but
/// upgraded installs keep it forever — still stored, still emitted by
/// `watchConfigFlags`, and still readable by name. Entries can be dropped from
/// this list once every install that could still carry the row has upgraded
/// past it.
const retiredConfigFlags = <String>[
  // The time tunnel always flies from memory to memory; the travel by depth
  // this flag was the alternative to was removed with it.
  'enable_time_tunnel_flight',
  // Embedding, sharing the vectors and search by meaning are always on: what
  // gates them now is the embedding model being downloaded, and sync being
  // set up.
  'enable_embeddings',
  'sync_embeddings',
  'enable_vector_search',
  // The standalone sidebar activity row was replaced by compact directional
  // badges on Settings, so this opt-in toggle no longer controls anything.
  'show_sync_activity_indicator',
  // Removed with the sync actor isolate (ADR 0046). Never read by any code
  // path: the actor it would have gated was never wired into the app.
  'enable_sync_actor',
  // The legacy Agents tab (never released, off by default) was superseded by
  // the unified Goals surface (`enable_unified_goals`); the tab, its list
  // page and its `/agents` routes were removed with it.
  'enable_agents_page',
  // The glass Navigate launcher became the only mobile navigation; the
  // five-slot bar and More sheet this flag opted out of were removed with it.
  'enable_mobile_navigation_launcher',
  // The sidebar navigation became the only mobile navigation; the Navigate
  // grid this flag was the alternative to was removed with it.
  'enable_mobile_sidebar_navigation',
  // Sync always runs in its worker isolate (ADR 0142); the in-process
  // composition this flag was the alternative to was removed with it.
  'use_isolate_sync',
  // The background day drafts whose results it announced were removed in
  // favour of the planning chat (ADR 0181).
  notifyDayPlanOutcomesFlag,
];
