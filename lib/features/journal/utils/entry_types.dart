/// Entry types available for filtering journal entries.
///
/// Used by:
/// - JournalPageController for filter state
/// - entry_type_gating.dart for computing allowed types
/// - Tests that reference entry types directly
const List<String> entryTypes = [
  'Task',
  'JournalEntry',
  'JournalEvent',
  'JournalAudio',
  'JournalImage',
  'JournalVideo',
  'SocialPost',
  'Listen',
  'CheckIn',
  'MeasurementEntry',
  'SurveyEntry',
  'WorkoutEntry',
  'HabitCompletionEntry',
  'QuantitativeEntry',
  'Checklist',
  'ChecklistItem',
  'AiResponse',
];

/// Types the Logbook leaves out until they are chosen in its filter. Of songs a
/// day can hold fifty, which would bury everything else.
const Set<String> quietEntryTypes = {'Listen'};
