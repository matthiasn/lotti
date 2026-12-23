import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/agent_wake_cadence.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_input.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/vector_clock.dart';

part 'entity_definitions.freezed.dart';
part 'entity_definitions.g.dart';

/// Represents a user correction to a checklist item title.
/// Captured when users manually edit titles to fix transcription/spelling errors.
@freezed
abstract class ChecklistCorrectionExample with _$ChecklistCorrectionExample {
  const factory({
    /// The original (incorrect) text before correction.
    required String before,

    /// The corrected (correct) text after user edit.
    required String after,

    /// When this correction was captured.
    DateTime? capturedAt,
  }) = _ChecklistCorrectionExample;

  factory fromJson(Map<String, dynamic> json) =>
      _$ChecklistCorrectionExampleFromJson(json);
}

/// Custom JSON converter for CategoryIcon enum.
///
/// Handles serialization and deserialization of CategoryIcon values to/from JSON strings.
/// Returns null for invalid inputs and logs warnings in debug mode for troubleshooting.
class CategoryIconConverter implements JsonConverter<CategoryIcon?, String?> {
  const new();

  @override
  CategoryIcon? fromJson(String? json) => CategoryIconExtension.fromJson(json);

  @override
  String? toJson(CategoryIcon? icon) => icon?.toJson();
}

enum AggregationType { none, dailySum, dailyMax, dailyAvg, hourlySum }

/// How a [MeasurableDataType] records a value.
///
/// Absent from JSON on every measurable that predates the choice kind, so
/// `null` reads as [number] everywhere — the original numeric measurable is
/// the default, never a migration.
enum MeasurableValueKind {
  /// A number, optionally carrying a unit ("750 ml", "7.5").
  number,

  /// One of the measurable's own [MeasurableChoice]s — a user-defined set of
  /// named values ("clear", "pale", "dark") rather than a quantity.
  choice,
}

/// One selectable value of a [MeasurableValueKind.choice] measurable.
///
/// The [id] is what a measurement stores and what stays constant for the
/// lifetime of the choice; the [title] is presentation and may be renamed at
/// any time without touching recorded history. That split is the whole point
/// of not using a Dart enum: a serialized enum value cannot be relabelled,
/// and a user's own vocabulary changes.
///
/// [archived] retires a choice from the recording surfaces without deleting
/// it, so entries that recorded it keep resolving to their title. `null` and
/// `false` both mean active; the field is nullable so older definitions
/// deserialize unchanged.
@freezed
abstract class MeasurableChoice with _$MeasurableChoice {
  const factory({
    required String id,
    required String title,
    @JsonKey(includeIfNull: false) bool? archived,
  }) = _MeasurableChoice;

  factory fromJson(Map<String, dynamic> json) =>
      _$MeasurableChoiceFromJson(json);
}

enum HabitCompletionType { success, skip, fail, open }

/// Which value a bounded habit completion signal compares with its threshold.
///
/// Unbounded "any entry" rules always use today's presence, regardless of
/// this setting.
enum HabitSignalValueBasis {
  /// Compare the current calendar day's aggregate with the threshold.
  today,

  /// Compare the trailing seven-day mean ending on the evaluated day.
  sevenDayAverage,

  /// Satisfy the rule when either today's aggregate or the trailing mean does.
  todayOrSevenDayAverage,
}

/// Origin of a habit completion entry.
enum HabitCompletionSource {
  /// Recorded by the user from the habits page or completion sheet.
  manual,

  /// Written by the auto-completion engine from recorded signals.
  auto,
}

@freezed
sealed class HabitSchedule with _$HabitSchedule {
  const factory daily({
    required int requiredCompletions,
    DateTime? showFrom,
    DateTime? alertAtTime,
  }) = DailyHabitSchedule;

  const factory weekly({
    required int requiredCompletions,
  }) = WeeklyHabitSchedule;

  const factory monthly({
    required int requiredCompletions,
  }) = MonthlyHabitSchedule;

  factory fromJson(Map<String, dynamic> json) => _$HabitScheduleFromJson(json);
}

@freezed
sealed class AutoCompleteRule with _$AutoCompleteRule {
  const factory health({
    required String dataType,
    num? minimum,
    num? maximum,
    @Default(HabitSignalValueBasis.today)
    @JsonKey(unknownEnumValue: HabitSignalValueBasis.today)
    HabitSignalValueBasis valueBasis,
    String? title,
  }) = AutoCompleteRuleHealth;

  /// A workout of [dataType] (the raw `workoutType` string as imported from
  /// Apple Health / Health Connect). With [valueType] set, [minimum] and
  /// [maximum] apply to that value of the day's workouts (minutes, km, kcal);
  /// with [valueType] null the rule is satisfied by any workout of that type.
  const factory workout({
    required String dataType,
    num? minimum,
    num? maximum,
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    WorkoutValueType? valueType,
    @Default(HabitSignalValueBasis.today)
    @JsonKey(unknownEnumValue: HabitSignalValueBasis.today)
    HabitSignalValueBasis valueBasis,
    String? title,
  }) = AutoCompleteRuleWorkout;

  const factory measurable({
    required String dataTypeId,
    num? minimum,
    num? maximum,
    @Default(HabitSignalValueBasis.today)
    @JsonKey(unknownEnumValue: HabitSignalValueBasis.today)
    HabitSignalValueBasis valueBasis,
    String? title,
  }) = AutoCompleteRuleMeasurable;

  const factory habit({
    required String habitId,
    String? title,
  }) = AutoCompleteRuleHabit;

  const factory and({
    required List<AutoCompleteRule> rules,
    String? title,
  }) = AutoCompleteRuleAnd;

  const factory or({
    required List<AutoCompleteRule> rules,
    String? title,
  }) = AutoCompleteRuleOr;

  const factory multiple({
    required List<AutoCompleteRule> rules,
    required int successes,
    String? title,
  }) = AutoCompleteRuleMultiple;

  factory fromJson(Map<String, dynamic> json) =>
      _$AutoCompleteRuleFromJson(json);
}

@freezed
sealed class EntityDefinition with _$EntityDefinition {
  const factory measurableDataType({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String displayName,
    required String description,
    required String unitName,
    required int version,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
    bool? private,
    bool? favorite,
    String? categoryId,
    AggregationType? aggregationType,

    /// [MeasurableValueKind.number] when absent. A kind this build does not
    /// know reads as `number` rather than failing the whole definition.
    @JsonKey(unknownEnumValue: MeasurableValueKind.number)
    MeasurableValueKind? valueKind,

    /// The selectable values of a [MeasurableValueKind.choice] measurable, in
    /// the order the user arranged them. Kept (harmlessly) when the kind is
    /// switched back to `number`, so a round trip loses nothing.
    List<MeasurableChoice>? choices,
  }) = MeasurableDataType;

  const factory categoryDefinition({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    required VectorClock? vectorClock,
    required bool private,
    required bool active,
    bool? favorite,
    String? color,
    String? categoryId,
    DateTime? deletedAt,
    String? defaultLanguageCode,
    @CategoryIconConverter() CategoryIcon? icon,

    /// The category's speech dictionary before the dictionary became an
    /// entity of its own ([SpeechDictionaryEntry]). Nothing writes it any
    /// more; `SpeechDictionaryMigration` reads it into entries scoped to this
    /// category, and it is kept so a device that migrates later still can.
    List<String>? speechDictionary,
    List<ChecklistCorrectionExample>? correctionExamples,

    /// Free text the user writes about the category — what it is, where the
    /// code lives, conventions, known pitfalls — carried verbatim into every
    /// task-agent wake and coding prompt for a task in it. Null or blank
    /// means the prompts carry nothing.
    String? knowledgeBrief,

    /// The GitHub repository (`owner/repo`) the category's tasks work in:
    /// the "+" picker on a task lists its open pull requests. Null when the
    /// category has none.
    String? githubRepository,

    /// Default inference profile ID for new tasks in this category.
    /// Enables speech-to-text and image analysis immediately on task creation.
    String? defaultProfileId,

    /// Opt-in switch for running inference automatically in this category —
    /// auto-transcription of new audio and auto-analysis of new images.
    /// Selecting a profile alone is NOT consent: profiles ship with automated
    /// skill assignments, so without this flag choosing one would silently
    /// start spending tokens. Nullable for JSON backward compatibility, and an
    /// absent key ⇒ `null` ⇒ **off**, including for categories that already
    /// had a profile before this flag existed.
    bool? automaticInferenceEnabled,

    /// Default agent template ID for new tasks in this category.
    /// An agent is auto-created from this template when a task is created.
    String? defaultTemplateId,

    /// Seed value for `AgentConfig.automaticUpdatesEnabled` on task agents
    /// created in this category — whether their agent wakes automatically
    /// when the task changes, rather than only when asked.
    ///
    /// This is a starting value, not a live gate: the per-task switch in the
    /// agent's internals panel stays authoritative afterwards, so turning this on
    /// later does not reach back into tasks that already exist. Independent
    /// of `automaticInferenceEnabled` — switching wakes off leaves automatic
    /// transcription and image analysis running.
    ///
    /// Nullable for JSON backward compatibility (absent key ⇒ `null` ⇒ off),
    /// which is the value `createTaskAgent` hardcoded before this existed.
    bool? automaticAgentWakesEnabled,

    /// How often task agents in this category wake on their own, unless a
    /// task chooses otherwise. Unlike `automaticAgentWakesEnabled` this is
    /// live: changing it reaches every task that follows the category. Null
    /// follows the app default — see `resolveAgentWakeCadence`. An unknown
    /// name from a newer build reads as null.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    AgentWakeCadence? agentWakeCadence,

    /// Default event-agent template ID for new events in this category.
    /// An event agent is auto-created from this template when an event is
    /// created. Independent of `defaultTemplateId` so enabling task agents
    /// does not implicitly spawn event agents. Nullable for JSON backward
    /// compatibility (absent key ⇒ `null` ⇒ no event agent).
    String? defaultEventTemplateId,

    /// Opt-in switch making this category available for day planning.
    /// Categories are NOT available by default — only categories with this
    /// flag set to `true` are offered for selection in the day plan.
    /// Nullable for JSON backward compatibility with already-synced
    /// categories (absent key ⇒ `null` ⇒ not available).
    bool? isAvailableForDayPlan,

    /// Where the category's thread runs in the time tunnel: the number of a
    /// place around the path, given once and kept for life, so the category
    /// is found in the same spot on every visit and device. Null until the
    /// tunnel first shows it.
    int? tunnelPlace,
  }) = CategoryDefinition;

  const factory labelDefinition({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    required String color,
    required VectorClock? vectorClock,
    String? description,
    int? sortOrder,
    List<String>? applicableCategoryIds,
    DateTime? deletedAt,
    bool? private,
  }) = LabelDefinition;

  const factory habit({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    required String description,
    required HabitSchedule habitSchedule,
    required VectorClock? vectorClock,
    required bool active,
    required bool private,
    AutoCompleteRule? autoCompleteRule,
    String? version,
    DateTime? activeFrom,
    DateTime? activeUntil,
    DateTime? deletedAt,
    @Deprecated('Tags concept removed — kept for JSON backward compatibility')
    String? defaultStoryId,
    String? categoryId,
    bool? priority,

    /// Whether an auto-completion derived from `autoCompleteRule` raises a
    /// notification. Defaults to true so habits created before the field
    /// existed keep the documented behaviour.
    @Default(true) bool autoCompleteNotify,

    /// The situation a promise answers ("when I want to skip a run"). A
    /// habit with a cue is a promise: it has no schedule to be due on, it
    /// is kept when its situation comes up, and it belongs to the goal in
    /// `goalAgentId`. A build that does not know these two fields drops
    /// them when it saves the habit (ADR 0195).
    String? cue,

    /// The goal agent a promise serves; set together with `cue`.
    String? goalAgentId,

    /// Whether this is a medicine: recorded as taken or skipped, without a
    /// streak, and never named in a notification (ADR 0208). A build that
    /// does not know the field drops it when it saves the habit.
    @Default(false) bool isMedicine,
  }) = HabitDefinition;

  const factory dashboard({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime lastReviewed,
    required String name,
    required String description,
    required List<DashboardItem> items,
    required String version,
    required VectorClock? vectorClock,
    required bool active,
    required bool private,
    DateTime? reviewAt,
    @Default(30) int days,
    DateTime? deletedAt,
    String? categoryId,
  }) = DashboardDefinition;

  /// One term of the speech dictionary, used to bias and correct
  /// transcription. [categoryIds] limits it to recordings in those
  /// categories; null or empty means every category. The id is derived from
  /// the normalized term (`speechDictionaryEntryId`), so the same term is
  /// one entry on every device however often it is added or migrated.
  /// Deleting soft-deletes it; the tombstone keeps a later migration from
  /// bringing it back.
  ///
  /// [misheardAs] holds spellings the term is known to come out as
  /// ("Cuban Eddies", "Cooper Netties" for "Kubernetes"): typed by the user or learned
  /// from the corrections a model made. They are evidence for the correction
  /// step, never replaced blindly — "Cuban Eddies" may be the place the speaker
  /// meant, which only the surrounding text can tell.
  const factory speechDictionaryEntry({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String term,
    required VectorClock? vectorClock,
    List<String>? categoryIds,
    List<String>? misheardAs,
    DateTime? deletedAt,
  }) = SpeechDictionaryEntry;

  factory fromJson(Map<String, dynamic> json) =>
      _$EntityDefinitionFromJson(json);
}

extension CategoryAutomation on CategoryDefinition {
  /// Automatic inference is opt-in, so an unset preference is off. Categories
  /// that predate the switch — including ones with an inference profile
  /// already selected — never run inference on their own until the user turns
  /// this on.
  bool get automaticInferenceEnabledEffective =>
      automaticInferenceEnabled ?? false;

  /// Automatic agent wakes are opt-in too, so an unset preference is off —
  /// the value `TaskAgentService.createTaskAgent` hardcoded before the
  /// category could express a preference, so upgrading changes nothing.
  bool get automaticAgentWakesEnabledEffective =>
      automaticAgentWakesEnabled ?? false;
}

@freezed
abstract class MeasurementData with _$MeasurementData {
  const factory({
    required DateTime dateFrom,
    required DateTime dateTo,
    required num value,
    required String dataTypeId,

    /// The [MeasurableChoice.id] recorded for a choice measurable. Set only
    /// for [MeasurableValueKind.choice]; [value] is then `1` — one occurrence
    /// — so every consumer that sums measurements per day counts recordings
    /// instead of breaking on a missing number.
    @JsonKey(includeIfNull: false) String? choiceId,
  }) = _MeasurementData;

  factory fromJson(Map<String, dynamic> json) =>
      _$MeasurementDataFromJson(json);
}

@freezed
abstract class AiResponseData with _$AiResponseData {
  const factory({
    required String model,
    required String systemMessage,
    required String prompt,
    required String thoughts,
    required String response,
    String? promptId,
    // ID of the [AiConfigSkill] that produced this response, when the
    // response was generated through the skill path (rather than the legacy
    // prompt path). Lets the UI distinguish between sibling skills that share
    // the same [AiResponseType] (e.g. coding-prompt, design-prompt, and
    // research-prompt all use [AiResponseType.promptGeneration]).
    String? skillId,
    List<AiActionItem>? suggestedActionItems,
    AiResponseType? type,

    /// Single-sentence summary of [response], for surfaces that have room for
    /// one line — the collapsed audio card is the first.
    ///
    /// Written from a pinned tool call's typed arguments, never parsed out of
    /// [response]. Null for every response type that does not publish tiers
    /// and for entries synced from a client that predates them, so readers
    /// need their own fallback rather than treating it as guaranteed.
    String? oneLiner,

    /// One-to-three-sentence summary of [response], shown where a card is
    /// collapsed but not reduced to a single line. Same provenance and same
    /// nullability caveat as [oneLiner].
    String? tldr,
    double? temperature,
    // Usage statistics (nullable for backward compatibility)
    int? inputTokens,
    int? outputTokens,
    int? thoughtsTokens,
    int? cachedInputTokens,
    // Processing duration in milliseconds
    int? durationMs,
    AiWorkAttribution? aiAttribution,
  }) = _AiResponseData;

  factory fromJson(Map<String, dynamic> json) => _$AiResponseDataFromJson(json);
}

@freezed
abstract class WorkoutData with _$WorkoutData {
  const factory({
    required DateTime dateFrom,
    required DateTime dateTo,
    required String id,
    required String workoutType,
    required num? energy,
    required num? distance,
    required String? source,
  }) = _WorkoutData;

  factory fromJson(Map<String, dynamic> json) => _$WorkoutDataFromJson(json);
}

@freezed
abstract class HabitCompletionData with _$HabitCompletionData {
  const factory({
    required DateTime dateFrom,
    required DateTime dateTo,
    required String habitId,
    HabitCompletionType? completionType,

    /// Who produced this completion. Manual entries always outrank auto ones
    /// for the same day; missing in entries written before the field existed.
    @Default(HabitCompletionSource.manual)
    @JsonKey(unknownEnumValue: HabitCompletionSource.manual)
    HabitCompletionSource source,

    /// For [HabitCompletionSource.auto]: which rule leaf fired, e.g. the
    /// measurable name and value, as shown on the habit row.
    String? autoCompleteReason,
  }) = _HabitCompletionData;

  factory fromJson(Map<String, dynamic> json) =>
      _$HabitCompletionDataFromJson(json);
}

enum WorkoutValueType {
  duration,
  distance,
  energy,
}

@freezed
sealed class DashboardItem with _$DashboardItem {
  const factory measurement({
    required String id,
    AggregationType? aggregationType,
  }) = DashboardMeasurementItem;

  const factory healthChart({
    required String color,
    required String healthType,
  }) = DashboardHealthItem;

  const factory workoutChart({
    required String workoutType,
    required String displayName,
    required String color,
    required WorkoutValueType valueType,
  }) = DashboardWorkoutItem;

  const factory habitChart({
    required String habitId,
  }) = DashboardHabitItem;

  const factory surveyChart({
    required Map<String, String> colorsByScoreKey,
    required String surveyType,
    required String surveyName,
  }) = DashboardSurveyItem;

  factory fromJson(Map<String, dynamic> json) => _$DashboardItemFromJson(json);
}

/// Choice-kind helpers on a [MeasurableDataType].
extension MeasurableDataTypeChoices on MeasurableDataType {
  /// Whether values are recorded as one of [choices] rather than a number.
  bool get isChoice => valueKind == MeasurableValueKind.choice;

  /// The choices still offered for recording, in the user's order. Archived
  /// choices are excluded; a definition with no list yields an empty list.
  List<MeasurableChoice> get activeChoices => [
    for (final choice in choices ?? const <MeasurableChoice>[])
      if (choice.archived != true) choice,
  ];

  /// The retired choices, in the user's order, so history stays legible and
  /// an editor can restore one.
  List<MeasurableChoice> get archivedChoices => [
    for (final choice in choices ?? const <MeasurableChoice>[])
      if (choice.archived == true) choice,
  ];

  /// The choice with [id], archived or not — history that recorded an
  /// archived choice still has to resolve its title. `null` when [id] is
  /// `null` or names no choice of this measurable.
  MeasurableChoice? choiceById(String? id) {
    if (id == null) return null;
    for (final choice in choices ?? const <MeasurableChoice>[]) {
      if (choice.id == id) return choice;
    }
    return null;
  }
}
