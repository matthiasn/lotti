import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/habits/ui/habit_outcome_words.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

void main() {
  final messages = AppLocalizationsEn();
  List<String> offered({required bool isMedicine}) => [
    for (final outcome in habitOutcomes(isMedicine: isMedicine))
      habitOutcomeLabel(messages, outcome, isMedicine: isMedicine),
  ];

  test('a medicine is taken or skipped; only a habit can be missed', () {
    expect(offered(isMedicine: false), ['Success', 'Skip', 'Missed']);
    expect(offered(isMedicine: true), ['Taken', 'Skipped']);
  });

  test('a day without an outcome says so, and a miss recorded before the '
      'habit became a medicine keeps its name', () {
    for (final open in [null, HabitCompletionType.open]) {
      expect(habitOutcomeLabel(messages, open, isMedicine: true), 'No entry');
    }
    expect(
      habitOutcomeLabel(messages, HabitCompletionType.fail, isMedicine: true),
      'Missed',
    );
  });
}
