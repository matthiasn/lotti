import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_switch.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';

void main() {
  for (final isMonths in [true, false]) {
    testWidgets('leads to the other way of looking back only, from '
        '${isMonths ? 'the months' : 'the flight'}', (tester) async {
      var switched = 0;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Center(
            child: TunnelSwitch(
              isMonths: isMonths,
              onSwitch: () => switched++,
            ),
          ),
        ),
      );
      // Each word has a ghost under it that keeps its width.
      await tester.tap(find.text(isMonths ? 'Months' : 'Flight').last);
      expect(switched, 0);
      await tester.tap(find.text(isMonths ? 'Flight' : 'Months').last);
      expect(switched, 1);
    });
  }
}
