const privateFlag = 'private';
const enableNotificationsFlag = 'enable_notifications';
// Which kinds of alert may reach the OS while `enable_notifications` is on.
// Seeded on, so switching notifications on means every kind until the user
// says otherwise on the Notifications settings page.
const notifyTaskSuggestionsFlag = 'notify_task_suggestions';
const notifyCheckInRemindersFlag = 'notify_check_in_reminders';
const notifyGoalAlertsFlag = 'notify_goal_alerts';
const notifyHabitRemindersFlag = 'notify_habit_reminders';
const notifyHabitAutoCompletionsFlag = 'notify_habit_auto_completions';

/// Retired with the background day drafts (ADR 0181): it is no longer
/// seeded, so it reads off, and a day-plan result an older build left on this
/// device stays in the inbox without an OS alert.
const notifyDayPlanOutcomesFlag = 'notify_day_plan_outcomes';

const notifySyncConflictsFlag = 'notify_sync_conflicts';

/// Whether the count of tasks in progress sits on the app icon (iOS, macOS).
const showTaskBadgeFlag = 'show_task_badge';

/// Whether an agent may re-word an armed alert with its banner's own copy —
/// off by default, because that copy lands on a lock screen (ADR 0074).
const notifyAgentCopyFlag = 'notify_agent_copy';
const recordLocationFlag = 'record_location';
const enableMatrixFlag = 'enable_matrix';
const enableTooltipFlag = 'enable_tooltip';
const enableAiStreamingFlag = 'enable_ai_streaming';
const enableQueryChatFlag = 'enable_query_chat';
const enableAiSummaryTtsFlag = 'enable_ai_summary_tts';
const enableCompanionFlag = 'enable_companion';
const enableFrontAgentFlag = 'enable_front_agent';
const enableHomeWidgetsFlag = 'enable_home_widgets';
const homeWidgetTitlesFlag = 'home_widget_titles';
const enableVoiceNoteInboxFlag = 'enable_voice_note_inbox';
const resendAttachments = 'resend_attachments';
const enableLoggingFlag = 'enable_logging';

const enableHabitsPageFlag = 'enable_habits_page';
const enableDashboardsPageFlag = 'enable_dashboards_page';
const enableUnifiedGoalsFlag = 'enable_unified_goals';
const enableDailyOsPageFlag = 'enable_daily_os_page';
const enableEventsFlag = 'enable_events';
const enableRelationshipsFlag = 'enable_relationships';
const enableSessionRatingsFlag = 'enable_session_ratings';
const enableProjectsFlag = 'enable_projects';

/// Markdown documents on tasks (ADR 0167): the Documents section, "Write a
/// document", and the task agent's and task chat's document tools. Off hides
/// all of them; documents already written stay stored and keep syncing.
const enableTaskDocumentsFlag = 'enable_task_documents';

const enableWhatsNewFlag = 'enable_whats_new';
const dailyOsOnboardingEnabledFlag = 'daily_os_onboarding_enabled';
const enableForkHealingFlag = 'enable_fork_healing';

/// The time tunnel: a tab for drifting back through the last year, and the
/// entries that lead into it from events, projects, people and categories. Off
/// hides them; marks already set on entries stay stored and keep syncing.
const enableTimeTunnelFlag = 'enable_time_tunnel';

/// Shows "Year in space" in Settings: the same year as the time tunnel,
/// drawn as a 3D world with the companion in it.
const enableYearInSpaceFlag = 'enable_year_in_space';

/// Travel through the time tunnel goes from memory to memory.
const enableTimeTunnelFlightFlag = 'enable_time_tunnel_flight';

const logSlowQueriesFlag = 'log_slow_queries';

const kDefaultScrollAlignment = 0.3;
