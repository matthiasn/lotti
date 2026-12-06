import 'package:freezed_annotation/freezed_annotation.dart';

part 'evening_plan.freezed.dart';
part 'evening_plan.g.dart';

/// What became of one planned item, set during its day or in the next
/// evening's session.
enum EveningPlanItemOutcome { open, done, moved, dropped }

/// The user's one decision on an item left unfinished from the day before.
enum EveningCarryOverDecision { tomorrow, move, drop }

/// One item of an evening plan, in the user's own wording.
@freezed
abstract class EveningPlanItem with _$EveningPlanItem {
  const factory({
    required String id,
    required String title,

    /// The task this item stands for, where one exists.
    String? taskId,

    /// The goal agent this item stands for, where one exists.
    String? goalId,
    int? estimateMinutes,

    /// The event the item follows ("after breakfast").
    String? startCue,

    /// A first step of about two minutes.
    String? firstStep,
    @Default(EveningPlanItemOutcome.open)
    @JsonKey(unknownEnumValue: EveningPlanItemOutcome.open)
    EveningPlanItemOutcome outcome,
  }) = _EveningPlanItem;

  factory fromJson(Map<String, dynamic> json) =>
      _$EveningPlanItemFromJson(json);
}

/// An item left unfinished on the day before the plan's, and what the user
/// decided about it. [id] is the previous plan's item id, or the task id for
/// a leftover that came from a task alone.
@freezed
abstract class EveningCarryOver with _$EveningCarryOver {
  const factory({
    required String id,
    required String title,
    String? taskId,
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    EveningCarryOverDecision? decision,

    /// The day a moved item went to; null means not picked yet.
    DateTime? movedTo,
  }) = _EveningCarryOver;

  factory fromJson(Map<String, dynamic> json) =>
      _$EveningCarryOverFromJson(json);
}

/// One turn of the planning chat: something the user said or typed, or the
/// agent's words with the planning cards it shows under them. [step] is the
/// name of the session step it was said at.
@freezed
abstract class EveningPlanTurn with _$EveningPlanTurn {
  const factory({
    required String step,
    required String text,
    required bool fromUser,

    /// The app asked the open card's question itself, after a tap and
    /// without a model: [text] is empty and the words are the step's own.
    @Default(false) bool fromApp,

    /// The cards shown under the turn: an A2UI v1.0 `createSurface` message
    /// of the planning catalog, or null for words alone.
    Map<String, dynamic>? surface,
  }) = _EveningPlanTurn;

  factory fromJson(Map<String, dynamic> json) =>
      _$EveningPlanTurnFromJson(json);
}

/// The plan for one day, made the evening before: one must-do and a few more
/// items, with what the session that produced it has settled so far.
///
/// A plan is a draft until [confirmedAt] is set. The first of [items] is the
/// must-do.
@freezed
abstract class EveningPlanData with _$EveningPlanData {
  const factory({
    /// The day the plan is for.
    required DateTime planDate,

    /// When the user confirmed the plan, or its latest change; null on a
    /// draft.
    DateTime? confirmedAt,

    /// Free minutes of the day as shown to the user during planning.
    int? freeMinutes,
    @Default([]) List<EveningPlanItem> items,

    /// Items the user named that are not in the plan (yet).
    @Default([]) List<EveningPlanItem> candidates,
    @Default([]) List<EveningCarryOver> carryOvers,

    /// The chat session that produced the plan; its model calls are billed
    /// under this run key.
    String? sessionId,
    @Default([]) List<EveningPlanTurn> turns,

    /// The opener was answered or skipped.
    @Default(false) bool openerDone,

    /// The user is done adding further items.
    @Default(false) bool furtherItemsDone,
  }) = _EveningPlanData;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$EveningPlanDataFromJson(json);

  bool get isConfirmed => confirmedAt != null;

  EveningPlanItem? get mustDo => items.firstOrNull;
}
