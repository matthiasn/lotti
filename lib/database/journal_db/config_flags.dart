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
      description: 'Enable experimental task, project and category chat?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableAiSummaryTtsFlag,
      description: 'Enable local AI summary playback?',
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableCompanionFlag,
      description: 'Show the companion character beside spoken summaries?',
      status: false,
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
    (notifyDayPlanOutcomesFlag, 'Notify about day plan results?'),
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
      status: false,
    ),
  );
  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableDailyOsPageFlag,
      description: 'Enable DailyOS Page?',
      status: false,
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
  await _turnOnTaskDocuments(db);

  await db.insertFlagIfNotExists(
    const ConfigFlag(
      name: enableForkHealingFlag,
      description: 'Enable agent fork healing?',
      status: false,
    ),
  );

  // No additional flags for label guardrails: always-on behavior.

  for (final flagName in retiredConfigFlags) {
    await db.deleteConfigFlag(flagName);
  }
}

/// Task documents are on by default (ADR 0190). An install that seeded the
/// flag off still holds that `false`, which seeding never overwrites, so it
/// is turned on here — but only while no version stamps it: a stamp means
/// someone set it, here or on a synced device, and their choice stays. The
/// write stamps it, so this runs once.
Future<void> _turnOnTaskDocuments(JournalDb db) async {
  final flag = await db.getConfigFlagByName(enableTaskDocumentsFlag);
  if (flag == null || flag.status) return;
  final stamped = await db.stampedConfigFlags();
  if (stamped.any((row) => row.flag.name == enableTaskDocumentsFlag)) return;
  await db.upsertConfigFlag(flag.copyWith(status: true));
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
];
