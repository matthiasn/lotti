import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_briefing_data.freezed.dart';
part 'day_briefing_data.g.dart';

/// What the planner's model wrote about a day when it was last asked: where
/// the day stands, a sentence on each task and goal it was told about, and
/// from when a goal is worth raising (ADR 0241). Everything else a briefing
/// shows is read live.
@freezed
abstract class DayBriefingData with _$DayBriefingData {
  const factory({
    /// One to three sentences: where the day stands and what matters next.
    required String lead,

    /// Whether private entries were shown when this was written, so it may
    /// name them.
    required bool mayNamePrivate,

    /// A sentence on where a task stands, by task id.
    @Default({}) Map<String, String> taskLines,

    /// A sentence on a goal for this day, by the goal's agent id.
    @Default({}) Map<String, String> goalLines,

    /// The minute of the day from which a goal is worth raising, by the
    /// goal's agent id; a goal without one is worth raising at any hour.
    @Default({}) Map<String, int> goalsFrom,
  }) = _DayBriefingData;

  factory fromJson(Map<String, dynamic> json) =>
      _$DayBriefingDataFromJson(json);
}
