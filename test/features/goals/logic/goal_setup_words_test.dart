import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/goals/logic/goal_setup_words.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/l10n/app_localizations_de.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

void main() {
  test('a measurement in words: written, said aloud, in another language '
      'and without a number', () {
    final en = AppLocalizationsEn();
    const pressure = GoalSetupMeasurement(
      measure: GoalSetupMeasure.bloodPressure,
      target: 135,
      lowerTarget: 85,
    );
    expect(
      goalSetupMeasurementText(en, pressure),
      'Blood pressure: at most 135/85',
    );
    expect(
      goalSetupMeasurementText(en, pressure, spoken: true),
      'Blood pressure: at most 135 over 85',
    );
    expect(
      goalSetupMeasurementText(
        en,
        const GoalSetupMeasurement(
          measure: GoalSetupMeasure.bloodPressure,
          target: 135,
        ),
        spoken: true,
      ),
      'Blood pressure: at most 135',
    );
    expect(
      goalSetupMeasurementText(
        AppLocalizationsDe(),
        const GoalSetupMeasurement(
          measure: GoalSetupMeasure.weight,
          target: 74.8,
        ),
      ),
      'Gewicht: höchstens 74,8 kg',
    );
    expect(
      goalSetupMeasurementText(
        en,
        const GoalSetupMeasurement(
          measure: GoalSetupMeasure.steps,
          target: 8000,
          direction: GoalDirection.atLeast,
        ),
      ),
      'Steps per day: at least 8,000',
    );
    expect(
      goalSetupMeasurementText(
        en,
        const GoalSetupMeasurement(measure: GoalSetupMeasure.weight),
      ),
      'Weight: no target yet',
    );
  });
}
