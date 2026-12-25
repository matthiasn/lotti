import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/components/task_list_items/design_system_task_status_glyph.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  testWidgets('every status has a mark of its own, in its colour', (
    tester,
  ) async {
    final marks = <String>{};
    for (final name in [
      'OPEN',
      'GROOMED',
      'IN PROGRESS',
      'BLOCKED',
      'ON HOLD',
      'DONE',
      'REJECTED',
    ]) {
      final status = taskStatusFromString(name);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(DesignSystemTaskStatusGlyph(status: status)),
      );
      final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
      final tokens = tester.element(find.byType(SvgPicture)).designTokens;

      marks.add((svg.bytesLoader as SvgAssetLoader).assetName);
      expect(
        svg.colorFilter,
        ColorFilter.mode(taskStatusAccent(tokens, status), BlendMode.srcIn),
      );
      expect(svg.width, IconSizes.s);
    }
    expect(marks, hasLength(7));
  });
}
