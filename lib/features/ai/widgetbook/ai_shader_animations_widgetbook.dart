import 'package:lotti/features/ai/ui/animation/ai_state_shader_animation.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

part 'ai_shader_animation_configs.dart';
part 'ai_shader_animation_use_cases.dart';
part 'ai_shader_animation_signal_widgets.dart';

WidgetbookFolder buildAiWidgetbookFolder() {
  return WidgetbookFolder(
    name: 'AI',
    children: [
      buildAiShaderAnimationsWidgetbookComponent(),
    ],
  );
}

WidgetbookComponent buildAiShaderAnimationsWidgetbookComponent() {
  return WidgetbookComponent(
    name: 'State shader animations',
    useCases: [
      WidgetbookUseCase(
        name: 'Thinking playground',
        builder: (context) => _ThinkingLineUseCase(
          config: _thinkingConfigFromKnobs(context),
        ),
      ),
      WidgetbookUseCase(
        name: 'Thinking route matrix',
        builder: (context) => _ThinkingRouteMatrixUseCase(
          config: _thinkingConfigFromKnobs(context),
        ),
      ),
    ],
  );
}
