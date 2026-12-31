import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_editing_controller.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_text_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  testWidgets('the format row acts on the line the cursor is in, keeps the '
      'field focused, and Undo is on once there is something to undo', (
    tester,
  ) async {
    final text = MarkdownEditingController(text: 'heaters');
    final undo = UndoHistoryController();
    final focus = FocusNode();
    addTearDown(() {
      text.dispose();
      undo.dispose();
      focus.dispose();
    });
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Column(
          children: [
            PageTextField(
              controller: text,
              focusNode: focus,
              undoController: undo,
              style: const TextStyle(fontSize: 14),
            ),
            MarkdownFormatRow(controller: text, undoController: undo),
          ],
        ),
      ),
    );
    VoidCallback? undoAction() => tester
        .widget<DesignSystemIconAction>(find.byKey(MarkdownFormatRowKeys.undo))
        .onPressed;
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(seconds: 1));
    expect(undoAction(), isNull);

    await tester.tap(find.byKey(MarkdownFormatRowKeys.heading));
    await tester.pump(const Duration(seconds: 1));
    expect(text.text, '## heaters');
    await tester.tap(find.byKey(MarkdownFormatRowKeys.list));
    await tester.pump(const Duration(seconds: 1));
    expect(text.text, '- heaters');
    await tester.tap(find.byKey(MarkdownFormatRowKeys.bold));
    await tester.pump(const Duration(seconds: 1));
    expect(text.text, '- **heaters**');
    expect(focus.hasFocus, isTrue);

    undoAction()!();
    await tester.pump();
    expect(text.text, '- heaters');
  });
}
