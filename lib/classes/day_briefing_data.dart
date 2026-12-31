import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_briefing_data.freezed.dart';
part 'day_briefing_data.g.dart';

/// What the planner's model wrote about a day when it was last asked: a few
/// sentences on where it stands (ADR 0248). The day's tasks and goals are not
/// in it: the Agenda lists them.
@freezed
abstract class DayBriefingData with _$DayBriefingData {
  const factory({
    /// One to three sentences: where the day stands and what matters next.
    required String lead,

    /// Whether private entries were shown when this was written, so it may
    /// name them.
    required bool mayNamePrivate,
  }) = _DayBriefingData;

  factory fromJson(Map<String, dynamic> json) =>
      _$DayBriefingDataFromJson(json);
}
