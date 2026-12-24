import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/widgets/plain_card_header.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  testWidgets('names the card without the agent accent', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const PlainCardHeader(
          icon: LottiIcons.notification,
          title: 'Reminders and briefings',
          subtitle: Text('Dormant'),
        ),
      ),
    );
    final context = tester.element(find.byType(PlainCardHeader));
    final colors = context.designTokens.colors;
    expect(
      tester.widget<Icon>(find.byIcon(LottiIcons.notification)).color,
      colors.text.mediumEmphasis,
    );
    expect(
      tester.getTopLeft(find.text('Reminders and briefings')).dy,
      lessThan(tester.getTopLeft(find.text('Dormant')).dy),
    );
    expect(
      tester.getSize(find.byType(PlainCardHeader)).height,
      greaterThanOrEqualTo(TapTargets.minimum),
    );
  });
}
