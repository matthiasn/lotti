import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';

/// The pill's colour dot; any colour when [color] is null.
Finder _dot([Color? color]) => find.descendant(
  of: find.byType(EventOverlayPill),
  matching: find.byWidgetPredicate((widget) {
    final decoration = widget is DecoratedBox ? widget.decoration : null;
    return decoration is BoxDecoration &&
        decoration.shape == BoxShape.circle &&
        (color == null || decoration.color == color);
  }),
);

void main() {
  group('EventOverlayPill', () {
    testWidgets('shows a colour dot + label when dotColor is set', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        const EventOverlayPill(label: 'Friends', dotColor: Colors.pink),
      );

      expect(find.text('Friends'), findsOneWidget);
      expect(_dot(Colors.pink), findsOneWidget);
    });

    testWidgets('shows only the label when no dotColor', (tester) async {
      await pumpEventComponent(
        tester,
        const EventOverlayPill(label: 'in 8 weeks'),
      );

      expect(find.text('in 8 weeks'), findsOneWidget);
      expect(_dot(), findsNothing);
      expect(
        find.descendant(
          of: find.byType(EventOverlayPill),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
    });

    testWidgets('a longer label than the room for it ends in an ellipsis', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        width: 120,
        EventOverlayPill(label: 'Penguin ' * 8, icon: LottiIcons.add),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(EventOverlayPill)).width, 120);
      expect(find.byIcon(LottiIcons.add), findsOneWidget);
      final label = tester.widget<Text>(find.textContaining('Penguin'));
      expect(label.overflow, TextOverflow.ellipsis);
      expect(label.maxLines, 1);
    });
  });
}
