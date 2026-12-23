import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_goal_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_goal_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../../goals/helpers/goal_task_fixtures.dart';

class _Goal extends TunnelGoalController {
  new(this.picked);

  final List<String?> picked;

  @override
  String? build() => null;

  @override
  Future<void> pick(String? id) async {
    picked.add(id);
    state = id;
  }
}

void main() {
  testWidgets('offers the steps and the goals, and lights by the one that is '
      'tapped', (tester) async {
    final picked = <String?>[];
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Consumer(
          builder: (context, ref, _) => Center(
            child: TextButton(
              onPressed: () => showTunnelGoalPicker(context, ref, [
                goalTestEntry('run', title: 'Run on the ice'),
                goalTestEntry('choir', title: 'Sing in tune'),
              ]),
              child: const Text('light'),
            ),
          ),
        ),
        overrides: [tunnelGoalProvider.overrideWith(() => _Goal(picked))],
      ),
    );

    for (final (title, id) in [
      ('Run on the ice', 'run'),
      ('Steps', null),
    ]) {
      await tester.tap(find.text('light'));
      await tester.pumpAndSettle();
      expect(find.text('Sing in tune'), findsOneWidget);
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text('Sing in tune'), findsNothing);
      expect(picked.last, id);
    }

    await tester.tap(find.text('light'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ICE');
    await tester.pumpAndSettle();
    expect(find.text('Run on the ice'), findsOneWidget);
    expect(find.text('Steps'), findsNothing);
  });
}
