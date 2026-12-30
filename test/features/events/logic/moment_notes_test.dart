import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/moment_notes.dart';
import 'package:lotti/l10n/app_localizations_de.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/logic/apple_moments.dart';

void main() {
  test('says a line each for what an event has no field for', () {
    const moment = AppleMoment(
      title: '',
      places: ['Ice pad 4'],
      heard: ['Slow Tide, The Rockhoppers'],
      workouts: [
        (name: 'Waddling', metres: 5230, duration: Duration(minutes: 42)),
        (name: null, metres: 40, duration: Duration(seconds: 20)),
      ],
      steps: 8214,
      mood: MomentMood.slightlyPleasant,
    );
    expect(
      momentNotes(AppLocalizationsEn(), moment, others: ['Oona', 'Bo']),
      '''
With: Oona, Bo
Waddling, 5.2 km, 42 min
Workout
8,214 steps
Slow Tide, The Rockhoppers
Mood: slightly pleasant''',
    );
    expect(momentNotes(AppLocalizationsDe(), moment, others: ['Oona']), '''
Mit: Oona
Waddling, 5,2 km, 42 min
Training
8.214 Schritte
Slow Tide, The Rockhoppers
Stimmung: etwas angenehm''');
  });

  test('is empty when there is nothing to say', () {
    expect(
      momentNotes(
        AppLocalizationsEn(),
        const AppleMoment(title: 'Ice walk', places: ['Harbour']),
        others: const [],
      ),
      isEmpty,
    );
  });

  test('names every mood', () {
    expect(
      [
        for (final mood in MomentMood.values)
          momentNotes(
            AppLocalizationsEn(),
            AppleMoment(title: '', mood: mood),
            others: const [],
          ),
      ],
      [
        'Mood: very unpleasant',
        'Mood: unpleasant',
        'Mood: slightly unpleasant',
        'Mood: neutral',
        'Mood: slightly pleasant',
        'Mood: pleasant',
        'Mood: very pleasant',
      ],
    );
  });
}
