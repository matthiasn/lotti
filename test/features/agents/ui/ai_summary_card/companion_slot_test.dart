import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_slot.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  test('overhangs by the side room of the full framing outside the bust '
      'window', () {
    const height = 100.0;
    final full = CompanionFraming.full.window;
    final bust = CompanionFraming.bust.window;
    expect(
      CompanionSlot.overhang(height),
      closeTo((full.width - bust.width) / 2 / full.height * height, 1e-9),
    );
  });

  testWidgets('takes the width of her bust and centres her full frame on it', (
    tester,
  ) async {
    const height = 200.0;
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const Center(
          child: CompanionSlot(
            height: height,
            child: SizedBox.expand(key: ValueKey('figure')),
          ),
        ),
      ),
    );
    final slot = tester.getRect(find.byType(CompanionSlot));
    final figure = tester.getRect(find.byKey(const ValueKey('figure')));
    expect(figure.height, height);
    expect(
      figure.width,
      closeTo(height * CompanionFraming.full.aspectRatio, 0.01),
    );
    expect(figure.center.dx, closeTo(slot.center.dx, 0.01));
    expect(
      slot.left - figure.left,
      closeTo(CompanionSlot.overhang(height), 0.01),
    );
  });
}
