import 'package:flutter/foundation.dart';

/// A category exposed to the day-agent layer. Mirrors the shape of
/// the real `CategoryDefinition` but stays minimal so the mock does
/// not depend on the categories feature directly.
@immutable
class DayAgentCategory {
  const new({
    required this.id,
    required this.name,
    required this.colorHex,
  });

  final String id;
  final String name;

  /// Hex string in `RRGGBB` form. The UI maps this to a real color
  /// at render time so the data layer stays platform-agnostic.
  final String colorHex;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DayAgentCategory &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          colorHex == other.colorHex;

  @override
  int get hashCode => Object.hash(id, name, colorHex);
}
