import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/features/events/ui/widgets/event_novelty_question.dart';

import '../../test_utils.dart';

void main() {
  testWidgets('asks, and takes each answer with one tap', (tester) async {
    final said = <EventNovelty>[];
    await pumpEventComponent(tester, EventNoveltyQuestion(onAnswer: said.add));

    expect(find.text('How new was it?'), findsOneWidget);
    for (final word in ['Routine', 'A bit different', 'First time']) {
      await tester.tap(find.text(word));
    }
    expect(said, EventNovelty.values);
  });
}
