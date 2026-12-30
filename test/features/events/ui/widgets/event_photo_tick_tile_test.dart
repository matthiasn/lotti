import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_tick_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';

void main() {
  testWidgets('says what it is and whether it is ticked, and takes a tap', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    for (final isChosen in [false, true]) {
      await pumpEventComponent(
        tester,
        EventPhotoTickTile(
          image: testImage(),
          label: 'Photo, 16:05',
          isChosen: isChosen,
          badge: const Text('Private'),
          onTap: () => taps++,
        ),
        width: 104,
        height: 104,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Photo, 16:05')),
        isSemantics(
          label: 'Photo, 16:05',
          hasCheckedState: true,
          isChecked: isChosen,
          hasTapAction: true,
        ),
      );
      expect(
        find.byIcon(LottiIcons.confirm),
        isChosen ? findsOneWidget : findsNothing,
      );
      expect(find.text('Private'), findsOneWidget);
      await tester.tap(find.byType(EventPhotoTickTile));
    }
    expect(taps, 2);
    semantics.dispose();
  });
}
