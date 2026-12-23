import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/logic/goal_habit_words.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

void main() {
  final en = AppLocalizationsEn();

  test('how often is every day, once or a number of times a week', () {
    expect(
      [
        for (final count in [1, 3, 7]) goalHabitCadence(en, count),
      ],
      ['Once a week', '3 times a week', 'Every day'],
    );
  });

  test('the details say everything known about the habit, and nothing that '
      'is not', () {
    expect(goalHabitDetails(en, const GoalHabitProposal(title: 'Dive')), '');
    expect(
      goalHabitDetails(
        en,
        GoalHabitProposal(
          title: 'Dive',
          perWeek: 3,
          habitId: 'dive',
          isMedicine: true,
          days: [DateTime(2027)],
          checkedBy: const AutoCompleteRule.measurable(
            dataTypeId: 'm-1',
            title: 'Dives',
          ),
          suggested: true,
        ),
      ),
      '3 times a week · 1 day already done · Already in your habits · '
      'Medicine · Checked off by Dives · My suggestion',
    );
  });
}
