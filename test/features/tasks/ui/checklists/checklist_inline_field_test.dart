import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_inline_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  late List<String> submitted;
  late int closed;
  setUp(() {
    submitted = [];
    closed = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    String initialValue = '',
    bool staysOpen = false,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        AppCommandHost(
          handlers: const {},
          platform: TargetPlatform.linux,
          child: Column(
            children: [
              ChecklistInlineField(
                initialValue: initialValue,
                staysOpen: staysOpen,
                onSubmit: submitted.add,
                onClose: () => closed++,
              ),
              const SizedBox(height: 100, child: Text('Elsewhere')),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('Done saves changed words, trimmed, and closes', (tester) async {
    await pump(tester, initialValue: 'Old');
    await tester.enterText(find.byType(TextField), ' New ');
    await tester.tap(find.text('Done'));
    expect(submitted, ['New']);
    expect(closed, 1);
  });

  testWidgets('unchanged or empty words are not saved', (tester) async {
    await pump(tester, initialValue: 'Old');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(closed, 1);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(closed, 2);
    expect(submitted, isEmpty);
  });

  testWidgets('Escape closes without saving', (tester) async {
    await pump(tester, initialValue: 'Old');
    await tester.enterText(find.byType(TextField), 'New');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(submitted, isEmpty);
    expect(closed, 1);
  });

  testWidgets('a tap elsewhere closes it only while nothing was typed', (
    tester,
  ) async {
    await pump(tester, staysOpen: true);
    await tester.enterText(find.byType(TextField), 'Half a tho');
    await tester.tapAt(tester.getCenter(find.text('Elsewhere')));
    expect(closed, 0);

    await tester.enterText(find.byType(TextField), '');
    await tester.tapAt(tester.getCenter(find.text('Elsewhere')));
    expect(closed, 1);
    expect(submitted, isEmpty);
  });
}
