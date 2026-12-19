import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/ds_ai_disc_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  late List<String> pressed;

  Future<void> pump(WidgetTester tester, {Widget? ring}) async {
    pressed = <String>[];
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        DsAiDiscButton(
          icon: LottiIcons.chat,
          label: 'Chat',
          onPressed: () => pressed.add('chat'),
          active: ring != null,
          ring: ring,
        ),
      ),
    );
  }

  BoxDecoration disc(WidgetTester tester) =>
      tester
              .widget<DecoratedBox>(
                find.descendant(
                  of: find.byType(DsAiDiscButton),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .decoration
          as BoxDecoration;

  testWidgets('a plain disc is edged, and a tap presses it', (tester) async {
    await pump(tester);

    expect(disc(tester).border, isNotNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.byType(DsAiDiscButton));
    expect(pressed, ['chat']);
  });

  testWidgets('with a ring, the ring is its edge: hugging it, no border '
      'inside it', (tester) async {
    await pump(
      tester,
      ring: const CircularProgressIndicator(value: 0.5),
    );

    expect(disc(tester).border, isNull);
    final ring = tester.getSize(find.byType(CircularProgressIndicator));
    final face = tester.getSize(
      find.descendant(
        of: find.byType(DsAiDiscButton),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(ring.width, DsAiDiscButton.ringSize);
    expect(ring.width - face.width, 2 * BorderWidths.emphasis);
  });
}
