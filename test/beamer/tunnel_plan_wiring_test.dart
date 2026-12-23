import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/tunnel_plan_wiring.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/relationships/ui/widgets/person_meeting_sheet.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_plan_port.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/relationships/helpers/test_people.dart';
import '../mocks/mocks.dart';
import '../widget_test_utils.dart';

void main() {
  final pip = makeTestPerson(id: 'pip', title: 'Pip Penguin');

  Future<void> pump(WidgetTester tester, {required bool enabled}) async {
    final db = MockJournalDb();
    when(() => db.journalEntityById('pip')).thenAnswer((_) async => pip);
    when(() => db.journalEntityById('gone')).thenAnswer((_) async => null);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Consumer(
          builder: (context, ref, _) {
            final plan = ref.watch(tunnelPlannerProvider);
            return Column(
              children: [
                for (final id in ['pip', 'gone'])
                  TextButton(
                    onPressed: plan == null ? null : () => plan(context, id),
                    child: Text(id),
                  ),
              ],
            );
          },
        ),
        overrides: [
          tunnelPlannerProvider.overrideWith(tunnelPlannerFromRelationships),
          configFlagProvider(
            enableRelationshipsFlag,
          ).overrideWith((ref) => Stream.value(enabled)),
          journalDbProvider.overrideWithValue(db),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets('opens the meeting sheet of the person', (tester) async {
    await pump(tester, enabled: true);
    // Someone deleted since the year was read has nothing to plan.
    await tester.tap(find.text('gone'));
    await tester.pumpAndSettle();
    expect(find.byType(PersonMeetingForm), findsNothing);
    await tester.tap(find.text('pip'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<PersonMeetingForm>(find.byType(PersonMeetingForm)).person,
      pip,
    );
  });

  testWidgets('plans nothing while People is off', (tester) async {
    await pump(tester, enabled: false);
    final button = tester.widget<TextButton>(find.byType(TextButton).first);
    expect(button.onPressed, isNull);
  });
}
