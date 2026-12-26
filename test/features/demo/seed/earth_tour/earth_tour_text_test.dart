import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/demo/seed/earth_tour/earth_tour_details.dart';
import 'package:lotti/features/demo/seed/earth_tour/earth_tour_plan.dart';
import 'package:lotti/features/demo/seed/earth_tour/earth_tour_text.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_en.dart';
import 'package:lotti/l10n/app_localizations.dart';

void main() {
  test('the tour is told in every language of the app', () {
    expect(
      earthTourTexts.keys.toSet(),
      {
        for (final locale in AppLocalizations.supportedLocales)
          locale.languageCode,
      },
    );
    expect(earthTourTextFor(const Locale('de', 'AT')).mission, 'Erdmission');
    expect(earthTourTextFor(const Locale('ja')), same(earthTourEn));
  });

  for (final MapEntry(key: language, value: text) in earthTourTexts.entries) {
    test('$language has words for everything in the plan, and no more', () {
      expect(text.people.keys.toSet(), tourPeople.toSet());
      expect(text.projects.keys.toSet(), {
        for (final it in tourProjects) it.key,
      });
      expect(text.events.keys.toSet(), {for (final it in tourEvents) it.key});
      expect(text.tasks.keys.toSet(), {for (final it in tourTasks) it.key});
      expect(text.days.keys.toSet(), earthTourEn.days.keys.toSet());

      for (final event in tourEvents) {
        expect(
          text.events[event.key]!.$3,
          hasLength(event.photos),
          reason: '${event.key} needs a caption for each photo',
        );
      }
      for (final task in tourTasks) {
        expect(
          text.tasks[task.key]!.$3,
          hasLength(earthTourEn.tasks[task.key]!.$3.length),
          reason: task.key,
        );
      }

      final all = [
        text.mission,
        text.science,
        for (final (name, about) in [
          ...text.people.values,
          ...text.projects.values,
        ]) ...[name, about],
        for (final (title, body, lines) in [
          ...text.events.values,
          ...text.tasks.values,
        ]) ...[title, body, ...lines],
        ...text.days.values,
      ];
      expect(all, everyElement(isNot(isEmpty)));
      expect(all.where((it) => it != it.trim()), isEmpty);
      // What the planner's own tool allows for a day.
      expect(text.days.values.where((it) => it.length > 500), isEmpty);
    });

    if (language != 'en') {
      test('$language repeats no sentence of the English tour', () {
        final english = {
          for (final (_, body, _) in earthTourEn.events.values) body,
          for (final (_, body, _) in earthTourEn.tasks.values) body,
          ...earthTourEn.days.values,
        };
        expect(
          [
            for (final (_, body, _) in text.events.values) body,
            for (final (_, body, _) in text.tasks.values) body,
            ...text.days.values,
          ].where(english.contains),
          isEmpty,
        );
      });
    }
  }
}
