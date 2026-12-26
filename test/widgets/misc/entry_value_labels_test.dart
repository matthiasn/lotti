import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/widgets/misc/entry_value_labels.dart';
import 'package:material_ui/material_ui.dart';

import '../../widget_test_utils.dart';

void main() {
  testWidgets('every value has a word of its own', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(
      [
        for (final days in [7, 14, 30, 90, 45])
          relationshipCadenceLabel(context, days),
      ],
      ['Weekly', 'Every two weeks', 'Monthly', 'Quarterly', 'Every 45 days'],
    );
    expect(
      [
        for (final type in ContactChannelType.values)
          contactChannelTypeLabel(context, type),
      ],
      ['Phone', 'Mobile', 'Email', 'Messaging'],
    );
    expect(
      [
        for (final type in CheckInInteractionType.values)
          checkInInteractionLabel(context, type),
      ],
      ['In person', 'Call', 'Video call', 'Message', 'Other'],
    );
    expect(
      [
        for (final sentiment in CheckInSentiment.values)
          checkInSentimentLabel(context, sentiment),
      ],
      ['Delightful', 'Good', 'Neutral', 'Strained', 'Difficult'],
    );
    expect(
      [
        for (final novelty in EventNovelty.values)
          eventNoveltyLabel(context, novelty),
      ],
      ['Routine', 'A bit different', 'First time'],
    );
    expect(
      [
        for (final intensity in EventIntensity.values)
          eventIntensityLabel(context, intensity),
      ],
      ['Lightly', 'Clearly', 'Deeply'],
    );
    expect(
      [
        for (final window in const [
          GoalWindow.day(),
          GoalWindow.rollingDays(count: 28),
          GoalWindow.calendarWeek(),
          GoalWindow.calendarMonth(),
        ])
          goalWindowLabel(context, window),
      ],
      ['a single day', 'rolling 28 days', 'calendar week', 'calendar month'],
    );
  });
}
