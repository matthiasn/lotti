import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/day_agent_plan_models.dart';

void main() {
  group('DayAgentEnergyBand', () {
    test('roundtrips through JSON', () {
      final band = DayAgentEnergyBand(
        start: DateTime(2026, 5, 25, 9),
        end: DateTime(2026, 5, 25, 12),
        level: DayAgentEnergyLevel.high,
        label: 'HIGH ENERGY',
      );

      final decoded = DayAgentEnergyBand.fromJson(
        jsonDecode(jsonEncode(band.toJson())) as Map<String, dynamic>,
      );

      expect(decoded, band);
      expect(decoded.hashCode, band.hashCode);
    });

    glados.Glados<_GeneratedEnergyBand>(
      glados.any.energyBand,
      glados.ExploreConfig(numRuns: 120),
    ).test('roundtrips generated bands through JSON', (generated) {
      final band = generated.toBand();

      final decoded = DayAgentEnergyBand.fromJson(
        jsonDecode(jsonEncode(band.toJson())) as Map<String, dynamic>,
      );

      expect(decoded, band, reason: '$generated');
      expect(decoded.toJson(), band.toJson(), reason: '$generated');
    }, tags: 'glados');
  });

  group('DayAgentLearningCard', () {});
}

class _GeneratedEnergyBand {
  const new({
    required this.startMinute,
    required this.durationMinute,
    required this.level,
    required this.labelIndex,
  });

  final int startMinute;
  final int durationMinute;
  final DayAgentEnergyLevel level;
  final int labelIndex;

  DayAgentEnergyBand toBand() {
    final start = DateTime(2026, 5, 25).add(
      Duration(minutes: startMinute % (24 * 60)),
    );
    return DayAgentEnergyBand(
      start: start,
      end: start.add(Duration(minutes: 1 + durationMinute % 360)),
      level: level,
      label: 'band-$labelIndex-${level.name}',
    );
  }

  @override
  String toString() {
    return '_GeneratedEnergyBand('
        'startMinute: $startMinute, durationMinute: $durationMinute, '
        'level: $level, labelIndex: $labelIndex)';
  }
}

extension _AnyDayAgentPlanModels on glados.Any {
  glados.Generator<DayAgentEnergyLevel> get energyLevel =>
      glados.AnyUtils(this).choose(DayAgentEnergyLevel.values);

  glados.Generator<_GeneratedEnergyBand> get energyBand =>
      glados.CombinableAny(this).combine4(
        glados.IntAnys(this).intInRange(0, 100000),
        glados.IntAnys(this).intInRange(0, 100000),
        energyLevel,
        glados.IntAnys(this).intInRange(0, 1000),
        (
          int startMinute,
          int durationMinute,
          DayAgentEnergyLevel level,
          int labelIndex,
        ) => _GeneratedEnergyBand(
          startMinute: startMinute,
          durationMinute: durationMinute,
          level: level,
          labelIndex: labelIndex,
        ),
      );
}
