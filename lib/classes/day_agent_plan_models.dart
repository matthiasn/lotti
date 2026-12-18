// Structured plan-adjacent models used by the Daily OS day-agent backend.

import 'package:meta/meta.dart';

/// Energy intensity shown behind the drafted day timeline.
enum DayAgentEnergyLevel {
  /// High-focus part of the day.
  high,

  /// Low-energy part of the day.
  low,

  /// Later recovery of focus.
  secondWind,
}

/// A timeline energy band emitted with a drafted plan.
@immutable
class DayAgentEnergyBand {
  /// Creates an energy band.
  const new({
    required this.start,
    required this.end,
    required this.level,
    required this.label,
  });

  /// Creates an energy band from JSON.
  factory fromJson(Map<String, dynamic> json) {
    return DayAgentEnergyBand(
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      level: DayAgentEnergyLevel.values.byName(json['level'] as String),
      label: json['label'] as String,
    );
  }

  /// Band start.
  final DateTime start;

  /// Band end.
  final DateTime end;

  /// Energy level.
  final DayAgentEnergyLevel level;

  /// Display label.
  final String label;

  /// Converts this band to JSON.
  Map<String, Object?> toJson() => {
    'start': start.toIso8601String(),
    'end': end.toIso8601String(),
    'level': level.name,
    'label': label,
  };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DayAgentEnergyBand &&
            other.start == start &&
            other.end == end &&
            other.level == level &&
            other.label == label;
  }

  @override
  int get hashCode => Object.hash(start, end, level, label);
}
