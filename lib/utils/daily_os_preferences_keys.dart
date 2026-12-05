// SettingsDb keys for persisted Daily OS preferences. The wire values are
// frozen for backward compatibility and must not be renamed without a
// migration. Kept in a standalone file so the sync layer can reference the
// keys without importing the Riverpod controller.

/// Key for the Daily OS greeting name. Synced across a user's devices via
/// `SyncMessage.dailyOsUserName` under last-write-wins.
const dailyOsUserNameSettingsKey = 'DAILY_OS_USER_NAME';

/// Key for the last-write timestamp (epoch millis) of
/// [dailyOsUserNameSettingsKey], used to resolve which device wins when the
/// greeting name is synced across devices.
const dailyOsUserNameUpdatedAtSettingsKey = 'DAILY_OS_USER_NAME_UPDATED_AT';

/// Key for the timestamp of the greeting name this device has actually
/// published to sync. When it lags [dailyOsUserNameUpdatedAtSettingsKey] (or is
/// absent for a pre-sync name), the controller bootstraps a one-time enqueue so
/// an existing or offline-set name reaches other devices without a re-edit.
const dailyOsUserNameSyncedAtSettingsKey = 'DAILY_OS_USER_NAME_SYNCED_AT';

/// Key for the JSON-encoded set of category ids excluded from the day flow.
const dailyOsExcludedCategoryIdsSettingsKey = 'DAILY_OS_EXCLUDED_CATEGORY_IDS';

/// One-shot coachmark flag: the timeline gesture hint has been retired.
const dailyOsTimelineGesturesLearnedSettingsKey =
    'DAILY_OS_TIMELINE_GESTURES_LEARNED';

/// Key for how many seconds the planner may spend on one day draft before the
/// attempt is abandoned. Absent means the default
/// (`DayAgentInferenceTimeoutPolicy.defaultDraft`); device-local, since it
/// follows the hardware this device runs inference on.
const dailyOsDraftTimeoutSecondsSettingsKey = 'DAILY_OS_DRAFT_TIMEOUT_SECONDS';

/// Whether the evening plan prompts on this device: `true` once the user
/// turned it on, which also set up the planning goal.
const dailyOsEveningPlanEnabledSettingsKey = 'DAILY_OS_EVENING_PLAN_ENABLED';

/// The evening plan reminder's time of day, in minutes since midnight.
/// Absent means the default; device-local, like the prompt itself.
const dailyOsEveningPlanReminderMinutesSettingsKey =
    'DAILY_OS_EVENING_PLAN_REMINDER_MINUTES';
