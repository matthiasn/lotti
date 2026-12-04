import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/widgetbook/ai_shader_animations_widgetbook.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  group('buildAiWidgetbookFolder', () {
    test('exposes the shader animation testbench use cases', () {
      final folder = buildAiWidgetbookFolder();

      // Guard the force-unwrap: an empty folder would otherwise throw an
      // opaque null-check error instead of a readable expectation failure.
      expect(folder.children, isNotNull);
      expect(folder.children, hasLength(1));
      final component = folder.children!.single as WidgetbookComponent;

      expect(folder.name, 'AI');
      expect(component.name, 'State shader animations');
      expect(component.useCases.map((useCase) => useCase.name), [
        'Thinking playground',
        'Thinking route matrix',
      ]);
    });
  });
}
