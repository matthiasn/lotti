import 'package:flutter/foundation.dart';

/// What the values of a scene goal count.
enum TunnelGoalUnit {
  /// Steps a day, the goal the tunnel starts with.
  steps,

  /// Something read off, such as a weight, in a unit of its own.
  reading,
  hoursADay,
  minutesADay,

  /// Done or not done on a day, as a habit is.
  timesAWeek,
}

/// The goal whose good weeks light the scene, without its values.
@immutable
class TunnelGoal {
  const new({
    this.id,
    this.title = '',
    this.unit = TunnelGoalUnit.steps,
    this.unitName,
    this.lessIsMore = false,
  });

  /// Null for the steps.
  final String? id;
  final String title;
  final TunnelGoalUnit unit;

  /// The unit of a [TunnelGoalUnit.reading], such as "kg".
  final String? unitName;

  /// Whether a week with less is the better one.
  final bool lessIsMore;
}
