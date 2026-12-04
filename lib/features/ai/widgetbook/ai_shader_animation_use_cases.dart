part of 'ai_shader_animations_widgetbook.dart';

class _ThinkingLineUseCase extends StatelessWidget {
  const _ThinkingLineUseCase({required this.config});

  final _ThinkingShaderConfig config;

  @override
  Widget build(BuildContext context) {
    return _WidgetbookCanvas(
      child: Center(
        child: AiThinkingLineShader(
          width: config.width,
          height: config.height,
          speed: config.speed,
          amplitude: config.amplitude,
          randomness: config.randomness,
          lineCount: config.lineCount,
          pulse: config.pulse,
          route: config.route,
          primaryColor: config.primaryColor,
          secondaryColor: config.secondaryColor,
          backgroundColor: config.backgroundColor,
          semanticsLabel: 'AI thinking shader preview',
        ),
      ),
    );
  }
}

class _ThinkingRouteMatrixUseCase extends StatelessWidget {
  const _ThinkingRouteMatrixUseCase({required this.config});

  final _ThinkingShaderConfig config;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;

    return _WidgetbookCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final route in AiThinkingShaderRoute.values) ...[
            _RoutePreview(
              label: route.label,
              width: config.width,
              child: AiThinkingLineShader(
                width: config.width,
                height: config.height,
                speed: config.speed,
                amplitude: config.amplitude,
                randomness: config.randomness,
                lineCount: config.lineCount,
                pulse: config.pulse,
                route: route,
                primaryColor: config.primaryColor,
                secondaryColor: config.secondaryColor,
                backgroundColor: config.backgroundColor,
                semanticsLabel: '${route.label} thinking shader preview',
              ),
            ),
            SizedBox(height: spacing.step5),
          ],
        ],
      ),
    );
  }
}
